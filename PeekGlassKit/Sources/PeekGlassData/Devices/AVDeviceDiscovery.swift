import AVFoundation
import CoreMediaIO
import PeekGlassDomain

/// Discovers USB-connected iOS devices through AVFoundation.
///
/// iOS devices only appear as capture devices after the CoreMediaIO
/// "allow screen capture devices" flag is set — the same switch QuickTime flips.
@MainActor
public final class AVDeviceDiscovery: DeviceDiscovery {
    private var observers: [NSObjectProtocol] = []

    public init() {
        Self.enableScreenCaptureDevices()
    }

    public func connectedDevices() -> [MirrorDevice] {
        AVCaptureDevice.DiscoverySession(deviceTypes: [.external], mediaType: .muxed, position: .unspecified)
            .devices
            .filter { $0.hasMediaType(.muxed) }
            .map { MirrorDevice(id: $0.uniqueID, name: $0.localizedName) }
    }

    public func observeChanges(_ handler: @escaping @MainActor () -> Void) {
        for name in [AVCaptureDevice.wasConnectedNotification, AVCaptureDevice.wasDisconnectedNotification] {
            observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { _ in
                MainActor.assumeIsolated { handler() }
            })
        }
    }

    private static func enableScreenCaptureDevices() {
        var address = CMIOObjectPropertyAddress(
            mSelector: CMIOObjectPropertySelector(kCMIOHardwarePropertyAllowScreenCaptureDevices),
            mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeGlobal),
            mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementMain)
        )
        var allow: UInt32 = 1
        CMIOObjectSetPropertyData(CMIOObjectID(kCMIOObjectSystemObject), &address, 0, nil,
                                  UInt32(MemoryLayout<UInt32>.size), &allow)
    }
}
