import SwiftUI
import SpeculoDomain
import SpeculoData
import SpeculoPresentation

@main
struct SpeculoApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        let app = appDelegate.composition

        // One window per device. The first opens without one, shows the setup steps and
        // becomes the mirror of the first device that connects.
        WindowGroup("Speculo", id: "mirror", for: String.self) { $deviceID in
            MirrorWindow(deviceID: $deviceID, makeSession: app.makeMirrorViewModel)
                .environment(app.devices)
                .environment(app.settings)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 320, height: 660)
        .commands { AppCommands(settings: app.settings, devices: app.devices) }

        // Adds Speculo › Settings… (⌘,) and opens a standard settings window.
        Settings {
            SettingsView(settings: app.settings)
                .environment(app.devices)
        }
    }
}
