import SwiftUI
import SpeculoDomain

/// The Device menu and the Window menu's Devices item.
public struct AppCommands: Commands {
    let settings: AppSettings
    @FocusedValue(\.mirror) private var context
    @Environment(\.openWindow) private var openWindow

    public init(settings: AppSettings) {
        self.settings = settings
    }

    public var body: some Commands {
        // A mirror window always belongs to a device, so there's nothing "new" to open.
        CommandGroup(replacing: .newItem) {}
        CommandMenu("Device") {
            MirrorMenuItems(context: context, settings: settings)
        }
        CommandGroup(before: .windowList) {
            Button("Devices") { openWindow(id: "devices") }
                .keyboardShortcut("0")
            Divider()
        }
    }
}
