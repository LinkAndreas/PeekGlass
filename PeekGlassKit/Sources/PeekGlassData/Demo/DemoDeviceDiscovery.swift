import PeekGlassDomain

/// Demo mode: one pretend device. Connected from the start, or plugged in later with
/// `plugIn(after:)`, to show the welcome window handing over to the device.
@MainActor
public final class DemoDeviceDiscovery: DeviceDiscovery {
    private let device: MirrorDevice
    private var isConnected: Bool
    private var onChange: (@MainActor () -> Void)?

    public init(screen: DemoScreen, connected: Bool = true) {
        device = MirrorDevice(id: "demo", name: screen.deviceName)
        isConnected = connected
    }

    public func connectedDevices() -> [MirrorDevice] { isConnected ? [device] : [] }
    public func observeChanges(_ handler: @escaping @MainActor () -> Void) { onChange = handler }

    /// Connects the device after a pause, as if it had just been plugged in.
    public func plugIn(after delay: Duration) {
        Task { @MainActor in
            try? await Task.sleep(for: delay)
            isConnected = true
            onChange?()
        }
    }
}

/// Demo mode needs no camera or microphone, so access is granted: from the start, or once the
/// welcome window asks for it.
@MainActor
public final class DemoCaptureAuthorization: CaptureAuthorizing {
    public private(set) var access: CaptureAccess
    public var soundAccess: CaptureAccess { access }
    /// Called when the pretend request is answered.
    public var onGranted: (() -> Void)?

    public init(granted: Bool = true) {
        access = granted ? .granted : .undecided
    }

    public func requestAccess() async -> CaptureAccess {
        try? await Task.sleep(for: .seconds(0.8))
        access = .granted
        onGranted?()
        return access
    }

    public func requestSoundAccess() async -> CaptureAccess { soundAccess }
}
