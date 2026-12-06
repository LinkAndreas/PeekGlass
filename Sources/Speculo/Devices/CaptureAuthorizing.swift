/// Whether the user has let the app receive device screens and sound.
enum CaptureAccess: Sendable {
    case undecided, granted, denied
}

/// Asks the system for permission to capture.
@MainActor
protocol CaptureAuthorizing {
    var access: CaptureAccess { get }
    func requestAccess() async -> CaptureAccess
}
