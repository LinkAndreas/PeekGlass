/// Access to device screens, which macOS treats as cameras, and their sound, which it treats as
/// a microphone.
@MainActor
public protocol CaptureAuthorizing {
    /// Screens: without it, nothing can be mirrored.
    var access: CaptureAccess { get }
    /// Sound: without it, mirroring works silently.
    var soundAccess: CaptureAccess { get }
    /// Asks for screens if not asked yet, and returns screen access afterwards.
    func requestAccess() async -> CaptureAccess
    /// Asks for sound if not asked yet, and returns sound access afterwards. Asked for the first
    /// time sound plays, not up front, so getting started takes one question.
    func requestSoundAccess() async -> CaptureAccess
}
