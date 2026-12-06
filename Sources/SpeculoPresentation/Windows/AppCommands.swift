import SwiftUI
import SpeculoDomain

/// The menu bar, trimmed to what a mirroring app needs:
/// - Device: captures and sound.
/// - View: frame, sizes, full screen.
/// - Window: Close, Minimize, Keep on Top, and connected devices without a window.
/// There are no documents, no text to edit and no help book, so File, Edit and Help are gone
/// (see AppDelegate).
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
        // Windows open for devices as they connect, so there's nothing "new" to open,
        // print or edit.
        CommandGroup(replacing: .newItem) {}
        CommandGroup(replacing: .importExport) {}
        CommandGroup(replacing: .printItem) {}
        CommandGroup(replacing: .undoRedo) {}
        CommandGroup(replacing: .pasteboard) {}
        CommandGroup(replacing: .textEditing) {}
        CommandGroup(replacing: .help) {}

        CommandMenu("Device") {
            CaptureMenuItems(context: context, settings: settings)
            Divider()
            SoundToggle(settings: settings)
        }

        CommandGroup(replacing: .sidebar) {}
        CommandGroup(replacing: .toolbar) {
            FrameMenu(settings: settings)
            Divider()
            SizeMenuItems(context: context)
            Divider()
            FullScreenButton(context: context)
        }

        // Zoom fights the locked aspect ratio, so only Minimize stays. Without a File menu,
        // macOS lists Close and Close All here itself.
        CommandGroup(replacing: .windowSize) {
            Button("Minimize") { NSApp.keyWindow?.miniaturize(nil) }
                .keyboardShortcut("m")
                .disabled(context == nil)
            KeepOnTopToggle(context: context)
        }

        // Open windows are already in the window list; offer only devices without one.
        CommandGroup(before: .windowList) {
            let closed = devices.devices.filter { !devices.mirroring.contains($0.id) }
            ForEach(closed) { device in
                Button("Open \(device.name)") { openWindow(id: "mirror", value: device.id) }
            }
            if !closed.isEmpty { Divider() }
        }
    }
}
