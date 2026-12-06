import AVFoundation
import ShowGlassDomain

/// macOS delivers device screens and sound as camera and microphone, so both are needed.
public struct AVCaptureAuthorization: CaptureAuthorizing {
    public init() {}

    public var access: CaptureAccess { Self.access(for: .video) }
    public var soundAccess: CaptureAccess { Self.access(for: .audio) }

    public func requestAccess() async -> CaptureAccess {
        if access == .undecided { _ = await AVCaptureDevice.requestAccess(for: .video) }
        if soundAccess == .undecided { _ = await AVCaptureDevice.requestAccess(for: .audio) }
        return access
    }

    private static func access(for media: AVMediaType) -> CaptureAccess {
        switch AVCaptureDevice.authorizationStatus(for: media) {
        case .authorized: .granted
        case .notDetermined: .undecided
        case .restricted: .restricted
        case .denied: .denied
        @unknown default: .denied
        }
    }
}
