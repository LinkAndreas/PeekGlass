import Foundation
import Observation
import SpeculoDomain

/// The app's view of connected devices: which are there, whether the app may mirror them,
/// and which already have a mirror window.
@MainActor @Observable
public final class DevicesViewModel {
    private(set) var devices: [MirrorDevice] = []
    /// Devices that currently have a mirror window.
    private(set) var mirroring: Set<String> = []
    /// Windows that have no device yet and take the next one that connects.
    private(set) var waitingWindows: Set<UUID> = []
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

    func setWaiting(_ window: UUID, _ waiting: Bool) {
        if waiting { waitingWindows.insert(window) } else { waitingWindows.remove(window) }
    }

    /// Connected devices without a window that haven't had one opened since they connected.
    /// Each is returned once per connection, so a window closed on purpose stays closed.
    func claimNewDevices() -> [MirrorDevice] {
        devices.filter { !mirroring.contains($0.id) && autoOpened.insert($0.id).inserted }
    }
}
