import AppKit
import SwiftUI
import SpeculoDomain

/// Gives every newly connected device a window. A window still waiting for a device takes
/// the first one itself (`adopt`); while such a window exists, the others leave it to it.
struct AutoOpenMirrors: ViewModifier {
    /// Set on a window that has no device yet.
    let adopt: ((MirrorDevice) -> Void)?

    @Environment(DevicesViewModel.self) private var manager
    @Environment(AppSettings.self) private var settings
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content
            .onChange(of: manager.devices, initial: true) { openNewDevices() }
            .onChange(of: manager.access) { openNewDevices() }
    }

    private func openNewDevices() {
        guard manager.isAuthorized else { return }
        if adopt == nil, !manager.waitingWindows.isEmpty { return }
        var devices = manager.claimNewDevices()
        var opened = false
        if let adopt, !devices.isEmpty {
            adopt(devices.removeFirst())
            opened = true
        }
        // Unclaimed devices stay listed in the Window menu.
        if settings.prefs.openWindowsAutomatically {
            for device in devices {
                openWindow(id: "mirror", value: device.id)
                opened = true
            }
        }
        if opened, settings.prefs.bringToFrontOnConnect { NSApp.activate() }
    }
}
