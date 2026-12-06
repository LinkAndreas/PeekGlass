import SwiftUI

/// How Speculo behaves: what happens when a device connects, how windows act, and sound.
struct GeneralSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("When a Device Connects") {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text("Open a window for it")
                    Text("When off, open devices from the Window menu.")
                }
                Toggle(isOn: $settings.prefs.bringToFrontOnConnect) {
                    Text("Bring Speculo to the front")
                    Text("Switch to Speculo as soon as the device’s window opens.")
                }
            }
            Section("Windows") {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("Each window can be changed later in the Device menu.")
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Text("Quit when the last window is closed")
                    Text("When off, Speculo keeps running and waits for a device.")
                }
            }
            Section("Sound") {
                Toggle(isOn: $settings.prefs.playAudio) {
                    Text("Play the device’s sound on this Mac")
                    Text("Music, videos and alerts from the device play through this Mac.")
                }
            }
        }
        .modifier(SettingsForm())
    }
}
