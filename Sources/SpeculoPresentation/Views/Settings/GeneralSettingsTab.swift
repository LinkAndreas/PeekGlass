import SwiftUI

/// How Speculo behaves: what happens when a device connects, how windows act, and sound.
struct GeneralSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("When a Device Connects") {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text("Open a window automatically")
                    Text("Otherwise, open it from the Window menu.")
                }
                Toggle(isOn: $settings.prefs.bringToFrontOnConnect) {
                    Text("Bring Speculo to the front")
                    Text("Switch to Speculo when the window opens.")
                }
            }
            Section("Windows") {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("They float above other apps. Change any window in the Device menu.")
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Text("Quit when the last window closes")
                    Text("Otherwise, Speculo stays open, ready for the next device.")
                }
            }
            Section("Sound") {
                Toggle(isOn: $settings.prefs.playAudio) {
                    Text("Play sound from the device")
                    Text("Hear music, videos and alerts on this Mac.")
                }
            }
        }
        .modifier(SettingsForm())
    }
}
