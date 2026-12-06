import SwiftUI
import SpeculoDomain

/// The Device menu, and the connected devices in the Window menu to bring back a closed one.
public struct AppCommands: Commands {
    let settings: AppSettings
    let devices: DevicesViewModel
    @FocusedValue(\.mirror) private var context
    @Environment(\.openWindow) private var openWindow

    public init(settings: AppSettings, devices: DevicesViewModel) {
        self.settings = settings
        self.devices = devices
    }

    public var body: some Commands {
        // Windows open for devices as they connect, so there's nothing "new" to open.
        CommandGroup(replacing: .newItem) {}
        CommandMenu("Device") {
            MirrorMenuItems(context: context, settings: settings)
        }
        CommandGroup(before: .windowList) {
            ForEach(devices.devices) { device in
                Button(device.name) { openWindow(id: "mirror", value: device.id) }
            }
            if !devices.devices.isEmpty { Divider() }
        }
    }
}
