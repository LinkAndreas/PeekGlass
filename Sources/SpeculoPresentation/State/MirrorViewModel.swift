import Foundation
import Observation
import SpeculoDomain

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
        let naming: CaptureFileNaming

        public init(capture: DeviceCapturing, preview: CapturePreviewSource, screenshots: Screenshotting,
                    recorder: ScreenRecording, recordings: RecordingRegistry, feedback: CaptureFeedback,
                    revealer: FileRevealing, destinations: CaptureDestinations, naming: CaptureFileNaming) {
            self.capture = capture
            self.preview = preview
            self.screenshots = screenshots
            self.recorder = recorder
            self.recordings = recordings
            self.feedback = feedback
            self.revealer = revealer
            self.destinations = destinations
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
        let url = (prefs.screenshotFolder ?? services.destinations.screenshots)
            .appendingPathComponent("\(services.naming.stem(deviceName: device?.name)).png")
        capture(prefs: prefs, saveTo: url)
    }

    func copyScreenshot(prefs: Preferences) {
        capture(prefs: prefs, saveTo: nil)
    }

    private func capture(prefs: Preferences, saveTo url: URL?) {
        let started = services.screenshots.capture(preferences: prefs.forCapture, saveTo: url) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                report("Couldn’t Save Screenshot", error.localizedDescription)
            case .success where url != nil:
                let copied = prefs.copyScreenshotWhenSaving ? " and copied" : ""
                show(SavedNotice(text: "Saved to \(folderName(of: url!))\(copied)", url: url))
            case .success:
                show(SavedNotice(text: "Copied", url: nil))
            }
        }
        guard started else { return }
        flashCount += 1
        if prefs.playScreenshotSound { services.feedback.play() }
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
        let url = (prefs.recordingFolder ?? services.destinations.recordings)
            .appendingPathComponent("\(services.naming.stem(deviceName: device?.name)).mov")
        do {
            try services.recorder.start(to: url, pictureSize: videoSize, preferences: prefs.forCapture)
            recordingStartedAt = Date()
        } catch {
            report("Couldn’t Start Recording", error.localizedDescription)
        }
    }

    public func stopRecording(reveal: Bool) {
        guard isRecording else { return }
        recordingStartedAt = nil
        let recordings = services.recordings
        recordings.recordingWillFinish()
        services.recorder.stop { [weak self] url in
            self?.recordingFinished(url, reveal: reveal)
            recordings.recordingDidFinish()
        }
    }

    private func recordingFinished(_ url: URL?, reveal: Bool) {
        guard let url else {
            report("Couldn’t Save Recording", "No video was written. Check that the device is unlocked and that the destination folder is writable.")
            return
        }
        if reveal {
            services.revealer.reveal(url)
        } else {
            show(SavedNotice(text: "Recording saved to \(folderName(of: url))", url: url))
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
