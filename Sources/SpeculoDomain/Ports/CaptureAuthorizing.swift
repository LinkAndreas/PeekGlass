/// Access to device screens, which macOS treats as cameras, and their sound, which it treats as
/// a microphone.
public protocol CaptureAuthorizing {
    /// Screens: without it, nothing can be mirrored.
    var access: CaptureAccess { get }
    /// Sound: without it, mirroring works silently.
    var soundAccess: CaptureAccess { get }
    /// Asks for both where not asked yet, and returns screen access afterwards.
    func requestAccess() async -> CaptureAccess
}
