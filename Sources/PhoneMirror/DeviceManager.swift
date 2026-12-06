import AppKit
import AVFoundation
import CoreMediaIO
import Observation

struct MirrorDevice: Identifiable, Hashable {
    let id: String      // AVCaptureDevice.uniqueID (stable per device)
    let name: String    // e.g. "Andreas' iPhone"
    let model: String   // "iOS Device" for iPhone / iPad
}

/// Finds iPhones/iPads connected via USB.
///
/// iOS devices only appear as capture devices after the CoreMediaIO
/// "allow screen capture devices" flag is set — the same switch QuickTime flips.
@MainActor @Observable
final class DeviceManager {
    private(set) var devices: [MirrorDevice] = []
    /// Devices that currently have a mirror window.
    private(set) var mirroring: Set<String> = []
    private(set) var authorization: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)

    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var autoOpened: Set<String> = []

    init() {
        Self.enableScreenCaptureDevices()

        let center = NotificationCenter.default
        for name in [AVCaptureDevice.wasConnectedNotification, AVCaptureDevice.wasDisconnectedNotification] {
            observers.append(center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            })
        }
        // Picks up permission changes made in System Settings.
        observers.append(center.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.authorization = AVCaptureDevice.authorizationStatus(for: .video)
                self?.refresh()
            }
        })

        refresh()
    }

    var isAuthorized: Bool { authorization == .authorized }

    func requestAccess() async {
        _ = await AVCaptureDevice.requestAccess(for: .video)
        _ = await AVCaptureDevice.requestAccess(for: .audio)
        authorization = AVCaptureDevice.authorizationStatus(for: .video)
        refresh()
    }

    func refresh() {
        let discovery = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external],
            mediaType: .muxed,
            position: .unspecified
        )
        devices = discovery.devices
            .filter { $0.hasMediaType(.muxed) }
            .map { MirrorDevice(id: $0.uniqueID, name: $0.localizedName, model: $0.modelID) }
        // Forget unplugged devices so they auto-open again on their next connection.
        autoOpened.formIntersection(devices.map(\.id))
    }

    func device(withID id: String) -> MirrorDevice? {
        devices.first { $0.id == id }
    }

    func captureDevice(for device: MirrorDevice) -> AVCaptureDevice? {
        AVCaptureDevice(uniqueID: device.id)
    }

    func setMirroring(_ id: String, _ active: Bool) {
        if active { mirroring.insert(id) } else { mirroring.remove(id) }
    }

    /// True once per connection, so only one window opens a mirror for a newly plugged device.
    func claimAutoOpen(_ id: String) -> Bool {
        autoOpened.insert(id).inserted
    }

    private static func enableScreenCaptureDevices() {
        var address = CMIOObjectPropertyAddress(
            mSelector: CMIOObjectPropertySelector(kCMIOHardwarePropertyAllowScreenCaptureDevices),
            mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeGlobal),
            mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementMain)
        )
        var allow: UInt32 = 1
        CMIOObjectSetPropertyData(
            CMIOObjectID(kCMIOObjectSystemObject),
            &address, 0, nil,
            UInt32(MemoryLayout<UInt32>.size), &allow
        )
    }
}
