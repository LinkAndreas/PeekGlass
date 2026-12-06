/// A connected iPhone or iPad, as the system reports it.
struct MirrorDevice: Identifiable, Hashable, Sendable {
    /// Stable per device across connections.
    let id: String
    /// The name the user gave the device, e.g. "Andreas’s iPhone".
    let name: String
}
