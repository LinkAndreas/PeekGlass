import SwiftUI
import SpeculoDomain

/// Opens a mirror window whenever a device is newly connected.
private struct AutoOpenMirrors: ViewModifier {
    @Environment(DevicesViewModel.self) private var manager
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content
            .onChange(of: manager.devices, initial: true) { openNewDevices() }
            .onChange(of: manager.access) { openNewDevices() }
    }

    private func openNewDevices() {
        guard manager.isAuthorized else { return }
        for device in manager.devices where manager.claimAutoOpen(device.id) {
            openWindow(id: "mirror", value: device.id)
        }
    }
}

extension View {
    func autoOpenMirrors() -> some View { modifier(AutoOpenMirrors()) }
}
