/// A connected iPhone or iPad, as the system reports it.
public struct MirrorDevice: Identifiable, Hashable, Sendable {
    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }

    /// Stable per device across connections.
    public let id: String
    /// The name the user gave the device, e.g. "Andreas’s iPhone".
    public let name: String
}
