import AppKit
import Observation
import PeekGlassDomain

/// One mirrored device as its window sees it: its state, and the screenshots and recordings
/// made from it. The work is done through the domain's ports.
@MainActor @Observable
public final class MirrorViewModel: RecordingStoppable {
    /// What a mirror needs from the rest of the app. Assembled by `AppComposition`.
    public struct Dependencies {
        let capture: DeviceCapturing
        let preview: CapturePreviewSource
        let screenshots: Screenshotting
        let recorder: ScreenRecording
        let recordings: RecordingRegistry
        let feedback: CaptureFeedback
        let revealer: FileRevealing
        let destinations: CaptureDestinations
        let desktop: DesktopAccess
        let naming: CaptureFileNaming

        public init(capture: DeviceCapturing, preview: CapturePreviewSource, screenshots: Screenshotting,
                    recorder: ScreenRecording, recordings: RecordingRegistry, feedback: CaptureFeedback,
                    revealer: FileRevealing, destinations: CaptureDestinations, desktop: DesktopAccess,
                    naming: CaptureFileNaming) {
            self.capture = capture
            self.preview = preview
            self.screenshots = screenshots
            self.recorder = recorder
            self.recordings = recordings
            self.feedback = feedback
            self.revealer = revealer
            self.destinations = destinations
            self.desktop = desktop
            self.naming = naming
        }
    }

    private(set) var state: MirrorState = .idle
    private(set) var device: MirrorDevice?
    /// Pixel size of incoming frames; changes when the device rotates or unfolds.
    private(set) var videoSize = DeviceKind.phone.placeholderPixels
    private(set) var recordingStartedAt: Date?
    /// Bumped on every screenshot so the view can flash.
    private(set) var flashCount = 0
    var errorTitle = ""
    var errorMessage: String?
    /// Short confirmation shown in the window after a screenshot or recording was saved.
    private(set) var notice: SavedNotice?
    /// Files handed out for captures still being written, so the next one gets another name.
    @ObservationIgnored private var pendingCaptures: [URL] = []

    public var isRecording: Bool { recordingStartedAt != nil }
    var canCapture: Bool { state == .live || state == .asleep }
    var preview: CapturePreviewSource { services.preview }

    @ObservationIgnored private let services: Dependencies
    @ObservationIgnored private var watchdog: Timer?
    @ObservationIgnored private var monitor = ConnectionMonitor()

    public init(dependencies: Dependencies) {
        services = dependencies
        services.recordings.register(self)
        services.capture.onPictureSizeChange { [weak self] size in self?.videoSize = size }
        // A runtime error or interruption leaves the preview frozen; restart the input.
        services.capture.onInterruption { [weak self] in self?.restartInput() }
    }

    // MARK: Connection

    func start(_ device: MirrorDevice) {
        stopCapture()
        if self.device?.id != device.id {
            videoSize = DeviceKind(guessingFrom: device.name).placeholderPixels
        }
        self.device = device
        monitor.didRestart(at: Date())
        state = .connecting
        services.capture.start(deviceID: device.id) { [weak self] reason in
            self?.state = .failed(reason)
        }
        watchdog = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
    }

    /// Device unplugged: keep the window and resume when it comes back.
    func suspend() {
        stopCapture()
        if device != nil { state = .disconnected }
    }

    /// The window is going away, so a finished recording is shown in Finder instead of in the window.
    func stop() {
        stopCapture(revealRecording: true)
        device = nil
        state = .idle
    }

    /// Starts the device again so its sound comes through, after microphone access was given.
    func reloadForSound() {
        services.capture.restartInput()
    }

    func setAudioPlayback(_ enabled: Bool) {
        services.capture.setAudioPlayback(enabled)
    }

    /// Starts over after a failure.
    func retry() {
        guard let device else { return }
        start(device)
    }

    private func stopCapture(revealRecording: Bool = false) {
        watchdog?.invalidate()
        watchdog = nil
        if isRecording { stopRecording(reveal: revealRecording) }
        services.capture.stop()
    }

    private func tick() {
        let decision = monitor.check(state, lastFrame: services.capture.lastFrameDate, now: Date())
        if decision.state != state { state = decision.state }
        if decision.restartInput { services.capture.restartInput() }
    }

    private func restartInput() {
        guard device != nil, state != .disconnected, state != .idle else { return }
        monitor.didRestart(at: Date())
        services.capture.restartInput()
    }

    // MARK: Screenshots

    /// Full-resolution PNG to the chosen folder (the Desktop unless changed in Settings).
    func saveScreenshot(prefs: Preferences) {
        let folder = saveFolder(chosen: prefs.screenshotFolder, fallback: services.destinations.screenshots)
        capture(prefs: prefs, saveTo: newCaptureURL(in: folder, fileExtension: "png"))
    }

    /// The folder chosen in Settings while it exists, else the Desktop, else `fallback` (Pictures
    /// or Movies) if the user didn't allow the Desktop. The first capture that would go to the
    /// Desktop asks for it.
    private func saveFolder(chosen: URL?, fallback: URL) -> URL {
        let destinations = services.destinations
        if destinations.usableFolder(chosen, standard: fallback) == fallback {
            DesktopAccessPrompt.askIfNeeded(services.desktop)
        }
        return destinations.usableFolder(chosen, standard: services.desktop.grantedFolder ?? fallback)
    }

    func copyScreenshot(prefs: Preferences) {
        capture(prefs: prefs, saveTo: nil)
    }

    private func capture(prefs: Preferences, saveTo url: URL?) {
        let started = services.screenshots.capture(preferences: prefs.forCapture, saveTo: url) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                report(L10n.Errors.saveScreenshotTitle, error.localizedDescription)
            case .success where url != nil:
                let folder = folderName(of: url!)
                let text = prefs.copyScreenshotWhenSaving
                    ? L10n.Notice.savedToAndCopied(folder)
                    : L10n.Notice.savedTo(folder)
                show(SavedNotice(text: text, url: url))
            case .success:
                show(SavedNotice(text: L10n.Notice.copied, url: nil))
            }
        }
        guard started else { return }
        flashCount += 1
        if prefs.playScreenshotSound { services.feedback.play() }
    }

    /// A file name no other capture has: neither one on disk nor one still being written.
    private func newCaptureURL(in folder: URL, fileExtension: String) -> URL {
        let destinations = services.destinations
        let pending = pendingCaptures
        let url = services.naming.url(in: folder, deviceName: device?.name, fileExtension: fileExtension) {
            pending.contains($0) || destinations.fileExists($0)
        }
        pendingCaptures.append(url)
        if pendingCaptures.count > 20 { pendingCaptures.removeFirst() }
        return url
    }

    func revealNotice() {
        if let url = notice?.url { services.revealer.reveal(url) }
        notice = nil
    }

    // MARK: Recording

    func toggleRecording(prefs: Preferences) {
        if isRecording { stopRecording(reveal: false) } else { startRecording(prefs: prefs) }
    }

    private func startRecording(prefs: Preferences) {
        guard canCapture else { return }
        let folder = saveFolder(chosen: prefs.recordingFolder, fallback: services.destinations.recordings)
        let url = newCaptureURL(in: folder, fileExtension: prefs.recordingFormat.fileExtension)
        do {
            try services.recorder.start(to: url, pictureSize: videoSize, preferences: prefs.forCapture)
            recordingStartedAt = Date()
        } catch {
            report(L10n.Errors.startRecordingTitle, error.localizedDescription)
        }
    }

    public func stopRecording(reveal: Bool) {
        guard isRecording else { return }
        recordingStartedAt = nil
        let recordings = services.recordings
        recordings.recordingWillFinish()
        let revealer = services.revealer
        services.recorder.stop { [weak self] url in
            if let self {
                recordingFinished(url, reveal: reveal)
            } else {
                // The window closed before the movie was finished: no window to report in.
                Self.recordingFinishedWithoutWindow(url, revealer: revealer)
            }
            recordings.recordingDidFinish()
        }
    }

    private static var recordingFailedMessage: String { L10n.Errors.saveRecordingMessage }

    private static func recordingFinishedWithoutWindow(_ url: URL?, revealer: FileRevealing) {
        if let url {
            revealer.reveal(url)
        } else {
            let alert = NSAlert()
            alert.messageText = L10n.Errors.saveRecordingTitle
            alert.informativeText = recordingFailedMessage
            alert.runModal()
        }
    }

    private func recordingFinished(_ url: URL?, reveal: Bool) {
        guard let url else {
            report(L10n.Errors.saveRecordingTitle, Self.recordingFailedMessage)
            return
        }
        if reveal {
            services.revealer.reveal(url)
        } else {
            show(SavedNotice(text: L10n.Notice.recordingSavedTo(folderName(of: url)), url: url))
        }
    }

    // MARK: Messages

    private func show(_ notice: SavedNotice) {
        self.notice = notice
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(4))
            if self?.notice == notice { self?.notice = nil }
        }
    }

    private func report(_ title: String, _ message: String) {
        errorTitle = title
        errorMessage = message
    }

    private func folderName(of file: URL) -> String {
        services.destinations.displayName(of: file.deletingLastPathComponent())
    }
}
