import SwiftUI

/// How ShowGlass behaves: what happens when a device connects, how windows act, and sound.
struct GeneralSettingsTab: View {
    let settings: AppSettings
    @Environment(DevicesViewModel.self) private var devices
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("When a Device Connects") {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text("Open a window automatically")
                    Text("Otherwise, open it from the Window menu.")
                }
                Toggle(isOn: $settings.prefs.bringToFrontOnConnect) {
                    Text("Bring ShowGlass to the front")
                    Text("Switch to ShowGlass when the window opens.")
                }
            }
            Section("Windows") {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("They float above other apps. Change any window in the Window menu.")
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Text("Quit when the last window closes")
                    Text("Otherwise, ShowGlass stays open, ready for the next device.")
                }
            }
            Section("Sound") {
                Toggle(isOn: $settings.prefs.playAudio) {
                    Text("Play sound from the device")
                    switch devices.soundAccess {
                    case .denied: Text("Turn on ShowGlass under Microphone in Privacy & Security to hear the device.")
                    case .restricted: Text("This Mac’s settings don’t let apps use the microphone, so the device stays silent.")
                    default: Text("Hear music, videos and alerts on this Mac.")
                    }
                }
                if devices.soundAccess == .denied {
                    LabeledContent("Microphone access is off") {
                        Button("Open System Settings") { openURL(PrivacySettings.microphone) }
                    }
                }
            }
        }
        .modifier(SettingsForm())
    }
}
