import AVFoundation
import SpeculoDomain

/// macOS delivers device screens and sound as camera and microphone, so both are needed.
public struct AVCaptureAuthorization: CaptureAuthorizing {
    public init() {}

    public var access: CaptureAccess {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .granted
        case .notDetermined: .undecided
        default: .denied
        }
    }

    public func requestAccess() async -> CaptureAccess {
        _ = await AVCaptureDevice.requestAccess(for: .video)
        _ = await AVCaptureDevice.requestAccess(for: .audio)
        return access
    }
}
