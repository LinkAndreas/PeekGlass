/// Asks the system for permission to capture.
@MainActor
public protocol CaptureAuthorizing {
    var access: CaptureAccess { get }
    func requestAccess() async -> CaptureAccess
}
