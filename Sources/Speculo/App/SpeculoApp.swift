import SwiftUI
import SpeculoDomain
import SpeculoData
import SpeculoPresentation

@main
struct SpeculoApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        let app = appDelegate.composition

        Window("Speculo", id: "devices") {
            DevicesView()
                .environment(app.devices)
                .environment(app.settings)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .commands { AppCommands(settings: app.settings) }

        WindowGroup("Mirror", id: "mirror", for: String.self) { $deviceID in
            MirrorWindow(deviceID: deviceID, makeSession: app.makeMirrorViewModel)
                .environment(app.devices)
                .environment(app.settings)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 320, height: 660)
    }
}
