import Foundation
import Observation
import PeekGlassDomain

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
    private(set) var soundAccess: CaptureAccess
    /// The access request is waiting for the user's answer.
    private(set) var isRequestingAccess = false
    /// Access was asked for but macOS didn't ask the user, so only System Settings can grant
    /// it. Happens when macOS can't show its prompt, for example for an app started from a
    /// shell, which macOS attributes to that shell's app.
    private(set) var requestWentUnanswered = false

    @ObservationIgnored private let discovery: DeviceDiscovery
    @ObservationIgnored private let authorization: CaptureAuthorizing
    @ObservationIgnored private var autoOpened: Set<String> = []
    /// Opens windows for newly connected devices while no window is open, when no window's
    /// own auto-opening can. Installed by the first window.
    @ObservationIgnored var openWhenNoWindows: (([MirrorDevice]) -> Void)?

    public init(discovery: DeviceDiscovery, authorization: CaptureAuthorizing) {
        self.discovery = discovery
        self.authorization = authorization
        access = authorization.access
        soundAccess = authorization.soundAccess
        discovery.observeChanges { [weak self] in self?.refresh() }
        refresh()
    }

    var isAuthorized: Bool { access == .granted }

    func requestAccess() async {
        guard !isRequestingAccess else { return }
        isRequestingAccess = true
        access = await authorization.requestAccess()
        isRequestingAccess = false
        requestWentUnanswered = access == .undecided
        refresh()
    }

    /// Asks for the device's sound the first time it would play. Returns true when that just
    /// turned it on, so a running mirror can pick the sound up.
    func requestSoundAccessIfNeeded() async -> Bool {
        guard isAuthorized, soundAccess == .undecided else { return false }
        soundAccess = await authorization.requestSoundAccess()
        return soundAccess == .granted
    }

    /// Picks up changes made outside the app, such as permission granted in System Settings.
    public func refresh() {
        let previous = access
        access = authorization.access
        soundAccess = authorization.soundAccess
        if access != previous { requestWentUnanswered = false }
        devices = discovery.connectedDevices()
        // Forget unplugged devices so they auto-open again on their next connection.
        autoOpened.formIntersection(devices.map(\.id))
        if isAuthorized, mirroring.isEmpty, waitingWindows.isEmpty, let openWhenNoWindows {
            let new = claimNewDevices()
            if !new.isEmpty { openWhenNoWindows(new) }
        }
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

    /// A connected device without a window, for a window waiting for one, even if its own
    /// window was closed before: a new window was asked for.
    func firstDeviceWithoutWindow() -> MirrorDevice? {
        devices.first { !mirroring.contains($0.id) }
    }

    /// Connected devices without a window that haven't had one opened since they connected.
    /// Each is returned once per connection, so a window closed on purpose stays closed.
    func claimNewDevices() -> [MirrorDevice] {
        devices.filter { !mirroring.contains($0.id) && autoOpened.insert($0.id).inserted }
    }
}
