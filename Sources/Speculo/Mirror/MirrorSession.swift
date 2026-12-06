import Foundation
import Observation

/// One mirrored device as the window sees it: its state, and the screenshots and recordings
/// made from it. The work itself is done by the services it's given.
@MainActor @Observable
final class MirrorSession: RecordingStoppable {
    enum State: Equatable {
        case idle
        case connecting
        case live
        case asleep
        case disconnected
        case failed(String)
    }

    /// What a session needs from the rest of the app. Assembled by `AppComposition`.
    struct Dependencies {
        let capture: DeviceCapturing
        let screenshots: ScreenshotService
        let movieWriters: MovieWriterMaking
        let recordings: RecordingRegistry
        let feedback: CaptureFeedback
        let revealer: FileRevealing
        let destinations: CaptureDestinations
        let naming: CaptureFileNaming
    }

    private(set) var state: State = .idle
    private(set) var device: MirrorDevice?
    /// Pixel size of incoming frames; changes when the device rotates or unfolds.
    private(set) var videoSize = CGSize(width: 1179, height: 2556)
    private(set) var recordingStartedAt: Date?
    /// Bumped on every screenshot so the view can flash.
    private(set) var flashCount = 0
    var errorTitle = ""
    var errorMessage: String?
    /// Short confirmation shown in the window after a screenshot or recording was saved.
    private(set) var notice: SavedNotice?

    var isRecording: Bool { recordingStartedAt != nil }
    var canCapture: Bool { state == .live || state == .asleep }
    var preview: CapturePreviewSource { services.capture }

    @ObservationIgnored private let services: Dependencies
    @ObservationIgnored private var watchdog: Timer?
    @ObservationIgnored private var lastRestart = Date.distantPast

    init(dependencies: Dependencies) {
        services = dependencies
        services.recordings.register(self)
        // A runtime error or interruption leaves the preview frozen; restart the input.
        services.capture.onInterruption { [weak self] in self?.restartInput() }
    }

    // MARK: Connection

    func start(_ device: MirrorDevice) {
        stopCapture()
        self.device = device
        lastRestart = Date()
        state = .connecting
        services.capture.frames.onSizeChange = { [weak self] size in
            Task { @MainActor in self?.videoSize = size }
        }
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

    /// iOS stops delivering frames while the display is off or locked, and after unlocking
    /// the stream often doesn't resume on its own. While frames are missing, the input is
    /// re-created every few seconds until they come back.
    private func tick() {
        let now = Date()
        let age = now.timeIntervalSince(services.capture.frames.latestFrameDate)
        switch state {
        case .connecting, .asleep:
            if age < 1 {
                state = .live
            } else if now.timeIntervalSince(lastRestart) > 3 {
                restartInput()
            }
        case .live:
            if age > 4 { state = .asleep }
        case .idle, .disconnected, .failed:
            break
        }
    }

    private func restartInput() {
        guard device != nil, state != .disconnected, state != .idle else { return }
        lastRestart = Date()
        services.capture.restartInput()
    }

    // MARK: Screenshots

    /// Full-resolution PNG to the Desktop and the clipboard.
    func saveScreenshot(prefs: Preferences) {
        let url = services.destinations.screenshots
            .appendingPathComponent("\(services.naming.stem(deviceName: device?.name)).png")
        capture(prefs: prefs, saveTo: url)
    }

    func copyScreenshot(prefs: Preferences) {
        capture(prefs: prefs, saveTo: nil)
    }

    private func capture(prefs: Preferences, saveTo url: URL?) {
        guard let frame = services.capture.frames.latestFrame else { return }
        flashCount += 1
        services.feedback.play()
        services.screenshots.capture(frame, prefs: prefs, saveTo: url) { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let error):
                report("Couldn’t Save Screenshot", error.localizedDescription)
            case .success where url != nil:
                show(SavedNotice(text: "Saved to \(folderName(of: url!))", url: url))
            case .success:
                show(SavedNotice(text: "Copied", url: nil))
            }
        }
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
        let layout = DeviceLayout(screenPixels: videoSize, flip: prefs.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 3840)
        let url = services.destinations.recordings
            .appendingPathComponent("\(services.naming.stem(deviceName: device?.name)).mov")
        do {
            // A framed recording keeps the transparent corners, like the window and screenshots.
            let writer = try services.movieWriters.makeWriter(url: url, size: canvas, alpha: prefs.showBezel, audio: true)
            services.capture.frames.beginRecording(RecordingJob(writer: writer, prefs: prefs, canvas: canvas))
            recordingStartedAt = Date()
        } catch {
            report("Couldn’t Start Recording", error.localizedDescription)
        }
    }

    func stopRecording(reveal: Bool) {
        guard isRecording else { return }
        recordingStartedAt = nil
        let recordings = services.recordings
        recordings.recordingWillFinish()
        services.capture.frames.endRecording { [weak self] url in
            Task { @MainActor in
                self?.recordingFinished(url, reveal: reveal)
                recordings.recordingDidFinish()
            }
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
