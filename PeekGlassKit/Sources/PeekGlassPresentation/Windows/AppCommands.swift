import SwiftUI
import PeekGlassDomain

/// The menu bar, trimmed to what a mirroring app needs:
/// - Edit: Copy Screenshot.
/// - Device: Save Screenshot, recording and sound.
/// - View: frame, sizes, full screen.
/// - Window: Close, Minimize, Keep on Top, and connected devices without a window.
/// macOS drops the empty File menu and lists Close in Window; Help keeps its menu search.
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
        CommandGroup(replacing: .pasteboard) {
            CopyScreenshotButton(context: context, settings: settings)
        }
        CommandGroup(replacing: .textEditing) {}
        CommandGroup(replacing: .help) {}

        CommandMenu(L10n.Menu.device) {
            CaptureMenuItems(context: context, settings: settings, includesCopy: false)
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

        // Zoom fights the locked aspect ratio, so only Minimize stays.
        CommandGroup(replacing: .windowSize) {
            Button(L10n.Menu.minimize) { NSApp.keyWindow?.miniaturize(nil) }
                .keyboardShortcut("m")
                .disabled(context == nil)
            KeepOnTopToggle(context: context)
        }

        // Open windows are already in the window list; offer only devices without one.
        CommandGroup(before: .windowList) {
            let closed = devices.devices.filter { !devices.mirroring.contains($0.id) }
            ForEach(closed) { device in
                Button(L10n.Menu.openDevice(device.name)) { openWindow(id: "mirror", value: device.id) }
            }
            if !closed.isEmpty { Divider() }
        }
    }
}
