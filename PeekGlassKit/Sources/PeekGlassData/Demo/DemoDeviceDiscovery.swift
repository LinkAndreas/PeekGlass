import PeekGlassDomain

/// Demo mode: one pretend device that is always connected.
@MainActor
public final class DemoDeviceDiscovery: DeviceDiscovery {
    private let device: MirrorDevice

    public init(screen: DemoScreen) {
        device = MirrorDevice(id: "demo", name: screen.deviceName)
    }

    public func connectedDevices() -> [MirrorDevice] { [device] }
    public func observeChanges(_ handler: @escaping @MainActor () -> Void) {}
}

/// Demo mode needs no camera or microphone, so access is always granted.
public struct DemoCaptureAuthorization: CaptureAuthorizing {
    public init() {}
    public var access: CaptureAccess { .granted }
    public var soundAccess: CaptureAccess { .granted }
    public func requestAccess() async -> CaptureAccess { .granted }
}
