/// Whether the user has let the app receive device screens (camera) or sound (microphone).
public enum CaptureAccess: Sendable {
    /// Not asked yet.
    case undecided
    case granted
    /// Declined; only System Settings can change it now.
    case denied
    /// Blocked by whoever manages this Mac; the user can't change it.
    case restricted
}
