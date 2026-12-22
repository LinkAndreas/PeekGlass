@preconcurrency import AVFoundation
import PeekGlassDomain

/// Captures a device with an AVCaptureSession: preview, frames for screenshots and recordings,
/// and the device's sound played on the Mac.
@MainActor
public final class AVDeviceCapture: DeviceCapturing {
    /// The latest picture and the feed for recordings, for the screenshot and recording adapters.
    let frames: FrameHub

    public var lastFrameDate: Date { frames.latestFrameDate }

    private let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let audioDataOutput = AVCaptureAudioDataOutput()
    private let audioPreview = AVCaptureAudioPreviewOutput()
    private let sessionQueue = DispatchQueue(label: "PeekGlass.session")
    private var deviceID: String?
    private var captureDevice: AVCaptureDevice?
    private var observers: [NSObjectProtocol] = []
    /// Counts starts and stops on the session queue, so a retry left over from an earlier start
    /// doesn't open a device after the window stopped or moved on to another.
    private let generation = SessionGeneration()

    public init() {
        let frameQueue = DispatchQueue(label: "PeekGlass.frames", qos: .userInteractive)
        frames = FrameHub(queue: frameQueue)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        // iOS devices send compressed H.264 (`avc1`) samples without a pixel buffer; asking for
        // BGRA makes the output decode them. Without it no frame is ever seen, and the window
        // waits for one forever.
        videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        videoOutput.setSampleBufferDelegate(frames, queue: frameQueue)
        audioDataOutput.setSampleBufferDelegate(frames, queue: frameQueue)
        audioPreview.volume = 1
    }

    /// The session's notifications would otherwise keep their handlers alive after the window closes.
    isolated deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    public func onPictureSizeChange(_ handler: @escaping @MainActor (CGSize) -> Void) {
        frames.onSizeChange = { size in
            Task { @MainActor in handler(size) }
        }
    }

    /// The live picture, for the window.
    public func makePreviewLayer() -> CALayer {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspect
        layer.backgroundColor = CGColor(gray: 0, alpha: 1)
        return layer
    }

    public func start(deviceID: String, onFailure: @escaping @MainActor (String) -> Void) {
        self.deviceID = deviceID
        frames.reset()
        guard let device = AVCaptureDevice(uniqueID: deviceID) else {
            onFailure(CaptureError.deviceUnavailable.localizedDescription)
            return
        }
        captureDevice = device

        let session = session
        let outputs: [AVCaptureOutput] = [videoOutput, audioDataOutput, audioPreview]
        let queue = sessionQueue
        let generation = generation
        sessionQueue.async {
            let current = generation.next()
            Self.configure(session, device: device, outputs: outputs, attemptsLeft: Self.inputAttempts,
                           queue: queue, isCurrent: { generation.value == current }, onFailure: onFailure)
        }
    }

    /// A device that is still connecting can refuse to become an input for a moment.
    private nonisolated static let inputAttempts = 4
    private nonisolated static let inputRetryDelay: DispatchTimeInterval = .milliseconds(750)

    /// Runs on the session queue. Tries again a few times while the device isn't ready yet.
    private nonisolated static func configure(_ session: AVCaptureSession, device: AVCaptureDevice,
                                              outputs: [AVCaptureOutput], attemptsLeft: Int, queue: DispatchQueue,
                                              isCurrent: @escaping () -> Bool,
                                              onFailure: @escaping @MainActor (String) -> Void) {
        guard isCurrent() else { return }
        let input: AVCaptureDeviceInput
        do {
            input = try makeInput(device)
        } catch {
            if attemptsLeft > 1 {
                queue.asyncAfter(deadline: .now() + inputRetryDelay) {
                    configure(session, device: device, outputs: outputs, attemptsLeft: attemptsLeft - 1,
                              queue: queue, isCurrent: isCurrent, onFailure: onFailure)
                }
            } else {
                Task { @MainActor in onFailure(CaptureError.inputRejected.localizedDescription) }
            }
            return
        }
        session.beginConfiguration()
        session.inputs.forEach(session.removeInput)
        session.outputs.forEach(session.removeOutput)
        do {
            guard session.canAddInput(input) else { throw CaptureError.inputRejected }
            session.addInput(input)
            for output in outputs where session.canAddOutput(output) {
                session.addOutput(output)
            }
            session.commitConfiguration()
            session.startRunning()
        } catch {
            session.commitConfiguration()
            let message = error.localizedDescription
            Task { @MainActor in onFailure(message) }
        }
    }

    /// `AVCaptureDeviceInput(device:)` raises an Objective-C exception, instead of throwing, when
    /// the device can't be used right now (for instance while it is still connecting); uncaught,
    /// that ends the app.
    nonisolated static func makeInput(_ device: AVCaptureDevice) throws -> AVCaptureDeviceInput {
        var result: Result<AVCaptureDeviceInput, Error>?
        try catchObjCException {
            result = Result { try AVCaptureDeviceInput(device: device) }
        }
        guard let result else { throw CaptureError.inputRejected }
        return try result.get()
    }

    public func restartInput() {
        guard let deviceID else { return }
        let session = session
        let fallback = captureDevice
        sessionQueue.async {
            guard let device = AVCaptureDevice(uniqueID: deviceID) ?? fallback,
                  let input = try? Self.makeInput(device) else { return }
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            if session.canAddInput(input) { session.addInput(input) }
            session.commitConfiguration()
            if !session.isRunning { session.startRunning() }
        }
    }

    public func stop() {
        let session = session
        let generation = generation
        sessionQueue.async {
            _ = generation.next()
            session.stopRunning()
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            session.commitConfiguration()
        }
    }

    public func setAudioPlayback(_ enabled: Bool) {
        audioPreview.volume = enabled ? 1 : 0
    }

    public func onInterruption(_ handler: @escaping @MainActor () -> Void) {
        for name in [AVCaptureSession.runtimeErrorNotification, AVCaptureSession.interruptionEndedNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: session, queue: .main) { _ in
                MainActor.assumeIsolated { handler() }
            })
        }
    }
}

/// A counter read and changed only on the session queue.
private final class SessionGeneration: @unchecked Sendable {
    private(set) var value = 0

    func next() -> Int {
        value += 1
        return value
    }
}

enum CaptureError: LocalizedError {
    case deviceUnavailable
    case inputRejected

    var errorDescription: String? {
        switch self {
        case .deviceUnavailable: String(localized: "error.capture.deviceUnavailable", defaultValue: "The device is no longer available. Reconnect it and try again.",
                                        comment: "Shown when the device disappeared while mirroring started")
        case .inputRejected: String(localized: "error.capture.inputRejected", defaultValue: "PeekGlass couldn’t use the device. Reconnect it and try again.",
                                    comment: "Shown when macOS refused the device as a capture source")
        }
    }
}
