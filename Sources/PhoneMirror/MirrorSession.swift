import AVFoundation
import AppKit
import CoreImage
import Observation

/// Capture session for one mirrored device: live preview, audio, screenshots,
/// recordings and display-off detection.
@MainActor @Observable
final class MirrorSession {
    enum State: Equatable {
        case idle
        case connecting
        case live
        case asleep
        case disconnected
        case failed(String)
    }

    private(set) var state: State = .idle
    private(set) var device: MirrorDevice?
    /// Pixel size of incoming frames; flips when the device rotates.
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

    @ObservationIgnored let session = AVCaptureSession()
    @ObservationIgnored private let videoOutput = AVCaptureVideoDataOutput()
    @ObservationIgnored private let audioDataOutput = AVCaptureAudioDataOutput()
    @ObservationIgnored private let audioPreview = AVCaptureAudioPreviewOutput()
    @ObservationIgnored private let sessionQueue = DispatchQueue(label: "PhoneMirror.session")
    @ObservationIgnored private let frameQueue: DispatchQueue
    @ObservationIgnored private let hub: FrameHub
    /// Screenshots are rendered and encoded here, so the window never stalls on ⌘S.
    @ObservationIgnored private let captureQueue = DispatchQueue(label: "PhoneMirror.screenshot", qos: .userInitiated)
    @ObservationIgnored private let renderer = FrameRenderer()
    @ObservationIgnored private var watchdog: Timer?
    @ObservationIgnored private var captureDevice: AVCaptureDevice?
    @ObservationIgnored private var lastRestart = Date.distantPast
    @ObservationIgnored private var sessionObservers: [NSObjectProtocol] = []

    init() {
        let queue = DispatchQueue(label: "PhoneMirror.frames", qos: .userInteractive)
        frameQueue = queue
        hub = FrameHub(queue: queue)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        // An empty dictionary keeps the device's native format: no per-frame conversion
        // for a stream that is only read for screenshots, recordings and sleep detection.
        videoOutput.videoSettings = [:]
        videoOutput.setSampleBufferDelegate(hub, queue: frameQueue)
        audioDataOutput.setSampleBufferDelegate(hub, queue: frameQueue)
        audioPreview.volume = 1
        RecordingTracker.sessions.add(self)

        // A runtime error or interruption leaves the preview frozen; restart the input.
        let center = NotificationCenter.default
        for name in [AVCaptureSession.runtimeErrorNotification, AVCaptureSession.interruptionEndedNotification] {
            sessionObservers.append(center.addObserver(forName: name, object: session, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.restartInput() }
            })
        }
    }

    // MARK: Connection

    func start(_ device: MirrorDevice, captureDevice: AVCaptureDevice) {
        stopCapture()
        self.device = device
        self.captureDevice = captureDevice
        lastRestart = Date()
        state = .connecting
        hub.reset()
        hub.onSizeChange = { [weak self] size in
            Task { @MainActor in self?.videoSize = size }
        }

        let session = session
        let outputs: [AVCaptureOutput] = [videoOutput, audioDataOutput, audioPreview]
        sessionQueue.async { [weak self] in
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            session.outputs.forEach(session.removeOutput)
            do {
                let input = try AVCaptureDeviceInput(device: captureDevice)
                guard session.canAddInput(input) else { throw MirrorError.inputRejected }
                session.addInput(input)
                for output in outputs where session.canAddOutput(output) {
                    session.addOutput(output)
                }
                session.commitConfiguration()
                session.startRunning()
            } catch {
                session.commitConfiguration()
                Task { @MainActor in self?.state = .failed(error.localizedDescription) }
            }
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
        audioPreview.volume = enabled ? 1 : 0
    }

    /// Starts over after a failure.
    func retry() {
        guard let device, let captureDevice else { return }
        start(device, captureDevice: captureDevice)
    }

    private func stopCapture(revealRecording: Bool = false) {
        watchdog?.invalidate()
        watchdog = nil
        if isRecording { stopRecording(reveal: revealRecording) }
        let session = session
        sessionQueue.async {
            session.stopRunning()
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            session.commitConfiguration()
        }
    }

    /// iOS stops delivering frames while the display is off or locked, and after unlocking
    /// the stream often doesn't resume on its own. While frames are missing, the input is
    /// re-created every few seconds until they come back.
    private func tick() {
        let now = Date()
        let age = now.timeIntervalSince(hub.lastFrameDate)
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

    /// Swaps in a fresh device input; outputs (and a running recording) stay attached.
    private func restartInput() {
        guard let device, state != .disconnected, state != .idle else { return }
        lastRestart = Date()
        let session = session
        let uniqueID = device.id
        let fallback = captureDevice
        sessionQueue.async {
            guard let captureDevice = AVCaptureDevice(uniqueID: uniqueID) ?? fallback,
                  let input = try? AVCaptureDeviceInput(device: captureDevice) else { return }
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            if session.canAddInput(input) { session.addInput(input) }
            session.commitConfiguration()
            if !session.isRunning { session.startRunning() }
        }
    }

    // MARK: Screenshots

    /// Exactly what the window shows: the framed device on a transparent background,
    /// or the bare screen when the frame is off.
    nonisolated private static func render(_ buffer: CVPixelBuffer, prefs: Preferences, renderer: FrameRenderer) -> CGImage? {
        let screen = CIImage(cvPixelBuffer: buffer)
        let layout = DeviceLayout(screenPixels: screen.extent.size, flip: prefs.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 8192)
        return renderer.cgImage(renderer.render(screen: screen, layout: layout, prefs: prefs, canvas: canvas), size: canvas)
    }

    /// Full-resolution PNG to the Desktop and the clipboard.
    func saveScreenshot(prefs: Preferences) {
        capture(prefs: prefs, save: true)
    }

    func copyScreenshot(prefs: Preferences) {
        capture(prefs: prefs, save: false)
    }

    private func capture(prefs: Preferences, save: Bool) {
        guard let buffer = hub.lastFrame else { return }
        feedback()
        let renderer = renderer
        let url = prefs.screenshotDirectory.appendingPathComponent("\(fileStem()).png")
        captureQueue.async { [weak self] in
            let image = Self.render(buffer, prefs: prefs, renderer: renderer)
            var failure: String?
            if save {
                if let image, let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) {
                    do { try png.write(to: url) } catch { failure = error.localizedDescription }
                } else {
                    failure = "The screenshot could not be rendered."
                }
            }
            Task { @MainActor in
                guard let self else { return }
                if let failure {
                    self.report("Couldn’t Save Screenshot", failure)
                    return
                }
                if let image { Self.copy(image) }
                self.show(save
                    ? SavedNotice(text: "Saved to \(Self.displayName(url.deletingLastPathComponent()))", url: url)
                    : SavedNotice(text: "Copied", url: nil))
            }
        }
    }

    func revealNotice() {
        if let url = notice?.url { NSWorkspace.shared.activateFileViewerSelecting([url]) }
        notice = nil
    }

    private func feedback() {
        flashCount += 1
        // Follows "Play user interface sound effects" in System Settings.
        let soundEffects = UserDefaults.standard.object(forKey: "com.apple.sound.uiaudio.enabled") as? Bool ?? true
        if soundEffects { NSSound(named: "Tink")?.play() }
    }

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

    private static func copy(_ image: CGImage) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([NSImage(cgImage: image, size: .zero)])
    }

    // MARK: Recording

    func toggleRecording(prefs: Preferences) {
        if isRecording { stopRecording() } else { startRecording(prefs: prefs) }
    }

    private func startRecording(prefs: Preferences) {
        guard canCapture else { return }
        let layout = DeviceLayout(screenPixels: videoSize, flip: prefs.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 3840)
        // A framed recording keeps the transparent corners, like the window and screenshots.
        let alpha = prefs.showBezel
        let url = prefs.recordingDirectory.appendingPathComponent("\(fileStem()).mov")

        do {
            let recorder = try Recorder(url: url, size: canvas, alpha: alpha, audio: true)
            hub.begin(RecordingJob(recorder: recorder, prefs: prefs, canvas: canvas))
            recordingStartedAt = Date()
        } catch {
            report("Couldn’t Start Recording", error.localizedDescription)
        }
    }

    /// `reveal` shows the file in Finder, for when the window can't show a confirmation any more.
    func stopRecording(reveal: Bool = false) {
        guard isRecording else { return }
        recordingStartedAt = nil
        RecordingTracker.finalizing += 1
        hub.end { [weak self] url in
            Task { @MainActor in
                if let url, reveal {
                    NSWorkspace.shared.activateFileViewerSelecting([url])
                } else if let url {
                    self?.show(SavedNotice(text: "Recording saved to \(Self.displayName(url.deletingLastPathComponent()))", url: url))
                } else {
                    self?.report("Couldn’t Save Recording", "No video was written. Check that the device is unlocked and that the destination folder is writable.")
                }
                RecordingTracker.finished()
            }
        }
    }

    // MARK: Helpers

    private func fileStem() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        let name = (device?.name ?? "iPhone").replacingOccurrences(of: "/", with: "-")
        return "\(name) \(formatter.string(from: Date()))"
    }

    private static func displayName(_ folder: URL) -> String {
        FileManager.default.displayName(atPath: folder.path)
    }
}

struct SavedNotice: Equatable {
    let id = UUID()
    let text: String
    /// The saved file, if there is one to show in Finder.
    let url: URL?
}

/// Lets the app delegate finish recordings before the app quits.
@MainActor
enum RecordingTracker {
    static let sessions = NSHashTable<MirrorSession>.weakObjects()
    /// Recordings that were stopped but whose file isn't finalised yet.
    static var finalizing = 0
    static var onFinished: (() -> Void)?

    static func finished() {
        finalizing = max(0, finalizing - 1)
        guard finalizing == 0 else { return }
        onFinished?()
        onFinished = nil
    }
}

enum MirrorError: LocalizedError {
    case inputRejected
    var errorDescription: String? { "The device could not be added to the capture session." }
}

/// Receives video and audio on the frame queue: keeps the latest frame for screenshots
/// and feeds an active recording.
final class FrameHub: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate,
                      AVCaptureAudioDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let queue: DispatchQueue
    private let lock = NSLock()
    private var frame: CVPixelBuffer?
    private var frameDate = Date.distantPast
    private var size = CGSize.zero
    private var job: RecordingJob?
    private var sizeHandler: (@Sendable (CGSize) -> Void)?

    /// Set from the main actor, called on the frame queue.
    var onSizeChange: (@Sendable (CGSize) -> Void)? {
        get { lock.withLock { sizeHandler } }
        set { lock.withLock { sizeHandler = newValue } }
    }

    init(queue: DispatchQueue) {
        self.queue = queue
    }

    var lastFrame: CVPixelBuffer? { lock.withLock { frame } }
    var lastFrameDate: Date { lock.withLock { frameDate } }

    func reset() {
        lock.withLock {
            frame = nil
            frameDate = .distantPast
            size = .zero
        }
    }

    func begin(_ job: RecordingJob) {
        lock.withLock { self.job = job }
    }

    func end(_ completion: @escaping @Sendable (URL?) -> Void) {
        let job: RecordingJob? = lock.withLock {
            defer { self.job = nil }
            return self.job
        }
        guard let job else {
            completion(nil)
            return
        }
        // Queued behind any frame being processed, so nothing is appended after finishing.
        queue.async { job.recorder.finish(completion) }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        if output is AVCaptureAudioDataOutput {
            lock.withLock { job }?.appendAudio(sampleBuffer)
            return
        }
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let newSize = CGSize(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let (changed, job, handler): (Bool, RecordingJob?, (@Sendable (CGSize) -> Void)?) = lock.withLock {
            frame = buffer
            frameDate = Date()
            defer { size = newSize }
            return (newSize != size, self.job, sizeHandler)
        }
        if changed { handler?(newSize) }
        job?.appendVideo(buffer, at: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
    }
}
