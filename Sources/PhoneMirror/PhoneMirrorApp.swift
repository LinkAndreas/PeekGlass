import SwiftUI

@main
struct PhoneMirrorApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var manager = DeviceManager()
    @State private var settings = AppSettings()

    var body: some Scene {
        Window("Devices", id: "devices") {
            DevicesView()
                .environment(manager)
                .environment(settings)
        }
        .windowResizability(.contentSize)
        .commands { AppCommands(settings: settings) }

        WindowGroup("Mirror", id: "mirror", for: String.self) { $deviceID in
            MirrorWindow(deviceID: deviceID)
                .environment(manager)
                .environment(settings)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 320, height: 660)

        Window("Frame Image", id: "framer") {
            FramerView()
                .environment(settings)
        }
        .defaultSize(width: 640, height: 720)

        Settings {
            SettingsView()
                .environment(settings)
        }
    }
}

struct AppCommands: Commands {
    let settings: AppSettings
    @FocusedValue(\.mirror) private var context
    @Environment(\.openWindow) private var openWindow

    var body: some Commands {
        // Replaces "New Window", which would open a mirror window without a device.
        CommandGroup(replacing: .newItem) {
            Button("Frame Image…") { openWindow(id: "framer") }
                .keyboardShortcut("f", modifiers: [.command, .shift])
        }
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

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    /// Stops running recordings and waits until their files are finalised before quitting.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        for session in RecordingTracker.sessions.allObjects where session.isRecording {
            session.stopRecording(reveal: true)
        }
        guard RecordingTracker.finalizing > 0 else { return .terminateNow }
        var replied = false
        let reply = {
            guard !replied else { return }
            replied = true
            sender.reply(toApplicationShouldTerminate: true)
        }
        RecordingTracker.onFinished = reply
        // Never let a stuck writer keep the app from quitting.
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: reply)
        return .terminateLater
    }
}
