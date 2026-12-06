import AVFoundation

/// macOS delivers device screens and sound as camera and microphone, so both are needed.
struct AVCaptureAuthorization: CaptureAuthorizing {
    var access: CaptureAccess {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .granted
        case .notDetermined: .undecided
        default: .denied
        }
    }

    func requestAccess() async -> CaptureAccess {
        _ = await AVCaptureDevice.requestAccess(for: .video)
        _ = await AVCaptureDevice.requestAccess(for: .audio)
        return access
    }
}
