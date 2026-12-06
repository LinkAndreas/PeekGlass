import Observation
import SpeculoDomain

/// The app's view of connected devices: which are there, whether the app may mirror them,
/// and which already have a mirror window.
@MainActor @Observable
public final class DevicesViewModel {
    private(set) var devices: [MirrorDevice] = []
    /// Devices that currently have a mirror window.
    private(set) var mirroring: Set<String> = []
    private(set) var access: CaptureAccess

    @ObservationIgnored private let discovery: DeviceDiscovery
    @ObservationIgnored private let authorization: CaptureAuthorizing
    @ObservationIgnored private var autoOpened: Set<String> = []

    public init(discovery: DeviceDiscovery, authorization: CaptureAuthorizing) {
        self.discovery = discovery
        self.authorization = authorization
        access = authorization.access
        discovery.observeChanges { [weak self] in self?.refresh() }
        refresh()
    }

    var isAuthorized: Bool { access == .granted }

    func requestAccess() async {
        access = await authorization.requestAccess()
        refresh()
    }

    /// Picks up changes made outside the app, such as permission granted in System Settings.
    public func refresh() {
        access = authorization.access
        devices = discovery.connectedDevices()
        // Forget unplugged devices so they auto-open again on their next connection.
        autoOpened.formIntersection(devices.map(\.id))
    }

    func device(withID id: String) -> MirrorDevice? {
        devices.first { $0.id == id }
    }

    func setMirroring(_ id: String, _ active: Bool) {
        if active { mirroring.insert(id) } else { mirroring.remove(id) }
    }

    /// True once per connection, so only one window opens a mirror for a newly plugged device.
    func claimAutoOpen(_ id: String) -> Bool {
        autoOpened.insert(id).inserted
    }
}
