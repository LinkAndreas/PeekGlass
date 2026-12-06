/// Asks the system for permission to capture.
@MainActor
protocol CaptureAuthorizing {
    var access: CaptureAccess { get }
    func requestAccess() async -> CaptureAccess
}
