@preconcurrency import AVFoundation

/// Captures a device with an AVCaptureSession: preview, frames for screenshots and recordings,
/// and the device's sound played on the Mac.
@MainActor
final class AVDeviceCapture: DeviceCapturing {
    var frames: FrameStream { hub }

    private let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let audioDataOutput = AVCaptureAudioDataOutput()
    private let audioPreview = AVCaptureAudioPreviewOutput()
    private let sessionQueue = DispatchQueue(label: "Speculo.session")
    private let hub: FrameHub
    private var deviceID: String?
    private var captureDevice: AVCaptureDevice?
    private var observers: [NSObjectProtocol] = []

    init() {
        let frameQueue = DispatchQueue(label: "Speculo.frames", qos: .userInteractive)
        hub = FrameHub(queue: frameQueue)
        videoOutput.alwaysDiscardsLateVideoFrames = true
        // An empty dictionary keeps the device's native format: no per-frame conversion
        // for a stream that is only read for screenshots, recordings and sleep detection.
        videoOutput.videoSettings = [:]
        videoOutput.setSampleBufferDelegate(hub, queue: frameQueue)
        audioDataOutput.setSampleBufferDelegate(hub, queue: frameQueue)
        audioPreview.volume = 1
    }

    func makePreviewLayer() -> CALayer {
        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspect
        layer.backgroundColor = CGColor(gray: 0, alpha: 1)
        return layer
    }

    func start(deviceID: String, onFailure: @escaping @MainActor (String) -> Void) {
        self.deviceID = deviceID
        hub.reset()
        guard let device = AVCaptureDevice(uniqueID: deviceID) else {
            onFailure(CaptureError.deviceUnavailable.localizedDescription)
            return
        }
        captureDevice = device

        let session = session
        let outputs: [AVCaptureOutput] = [videoOutput, audioDataOutput, audioPreview]
        sessionQueue.async {
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            session.outputs.forEach(session.removeOutput)
            do {
                let input = try AVCaptureDeviceInput(device: device)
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
    }

    func restartInput() {
        guard let deviceID else { return }
        let session = session
        let fallback = captureDevice
        sessionQueue.async {
            guard let device = AVCaptureDevice(uniqueID: deviceID) ?? fallback,
                  let input = try? AVCaptureDeviceInput(device: device) else { return }
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            if session.canAddInput(input) { session.addInput(input) }
            session.commitConfiguration()
            if !session.isRunning { session.startRunning() }
        }
    }

    func stop() {
        let session = session
        sessionQueue.async {
            session.stopRunning()
            session.beginConfiguration()
            session.inputs.forEach(session.removeInput)
            session.commitConfiguration()
        }
    }

    func setAudioPlayback(_ enabled: Bool) {
        audioPreview.volume = enabled ? 1 : 0
    }

    func onInterruption(_ handler: @escaping @MainActor () -> Void) {
        for name in [AVCaptureSession.runtimeErrorNotification, AVCaptureSession.interruptionEndedNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: session, queue: .main) { _ in
                MainActor.assumeIsolated { handler() }
            })
        }
    }
}

enum CaptureError: LocalizedError {
    case deviceUnavailable
    case inputRejected

    var errorDescription: String? {
        switch self {
        case .deviceUnavailable: "The device is no longer available. Reconnect it and try again."
        case .inputRejected: "The device could not be added to the capture session."
        }
    }
}
