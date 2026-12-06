/// Where a mirror stands with its device.
public enum MirrorState: Equatable, Sendable {
    /// No device yet.
    case idle
    /// Waiting for the first picture: the device may need unlocking or trusting.
    case connecting
    case live
    /// The device stopped sending pictures: its display is off or locked.
    case asleep
    case disconnected
    case failed(String)
}
