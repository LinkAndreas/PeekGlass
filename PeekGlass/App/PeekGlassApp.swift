import SwiftUI
import PeekGlassDomain
import PeekGlassData
import PeekGlassPresentation

@main
struct PeekGlassApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        let app = appDelegate.composition

        // Opens at launch: welcome, access and connecting. Hands over to a device's window as
        // soon as one connects, and stays out of the way when one is already plugged in.
        Window(WelcomeWindow.title, id: WelcomeWindow.id) {
            WelcomeWindow()
                .environment(app.devices)
                .environment(app.settings)
                .defaultAppStorage(app.viewDefaults)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)
        .restorationBehavior(.disabled)
        .commandsRemoved()

        // One window per device, in the device's frame, opened as each device connects.
        WindowGroup("PeekGlass", id: "mirror", for: String.self) { $deviceID in
            MirrorWindow(deviceID: $deviceID, makeSession: app.makeMirrorViewModel)
                .environment(app.devices)
                .environment(app.settings)
                .defaultAppStorage(app.viewDefaults)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 320, height: 660)
        .commands { AppCommands(settings: app.settings, devices: app.devices) }

        // Adds PeekGlass › Settings… (⌘,) and opens a standard settings window.
        Settings {
            SettingsView(settings: app.settings, shutter: app.shutter, desktop: app.desktop)
                .environment(app.devices)
                .defaultAppStorage(app.viewDefaults)
        }
    }
}
