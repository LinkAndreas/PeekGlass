/// Finds connected iPhones and iPads.
@MainActor
protocol DeviceDiscovery: AnyObject {
    func connectedDevices() -> [MirrorDevice]
    /// Calls `handler` whenever a device is connected or disconnected.
    func observeChanges(_ handler: @escaping @MainActor () -> Void)
}
