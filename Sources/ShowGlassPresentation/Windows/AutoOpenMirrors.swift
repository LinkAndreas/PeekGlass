import AppKit
import SwiftUI
import ShowGlassDomain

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
            .onAppear(perform: installOpenerForNoWindows)
    }

    /// Lets the device list open windows once every window is closed (when ShowGlass keeps
    /// running), since this modifier only runs inside an open window.
    private func installOpenerForNoWindows() {
        let openWindow = openWindow, settings = settings
        manager.openWhenNoWindows = { devices in
            guard settings.prefs.openWindowsAutomatically else { return }
            for device in devices { openWindow(id: "mirror", value: device.id) }
            if settings.prefs.bringToFrontOnConnect { NSApp.activate() }
        }
    }

    private func openNewDevices() {
        guard manager.isAuthorized else { return }
        if adopt == nil, !manager.waitingWindows.isEmpty { return }
        var devices = manager.claimNewDevices()
        var opened = false
        // A waiting window takes a device even if that device's window was closed earlier:
        // reopening from the Dock should show the device that is plugged in.
        if let adopt, let device = devices.first ?? manager.firstDeviceWithoutWindow() {
            devices.removeAll { $0.id == device.id }
            adopt(device)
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
