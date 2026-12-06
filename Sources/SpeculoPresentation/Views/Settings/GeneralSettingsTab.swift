import SwiftUI

/// How Speculo behaves: what happens when a device connects, how windows act, and sound.
struct GeneralSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("When a Device Connects") {
                Toggle("Open its window", isOn: $settings.prefs.openWindowsAutomatically)
                Toggle("Bring Speculo to the front", isOn: $settings.prefs.bringToFrontOnConnect)
            }
            Section("Windows") {
                Toggle("Keep new windows on top", isOn: $settings.prefs.keepNewWindowsOnTop)
                Toggle("Quit when the last window is closed", isOn: $settings.prefs.quitWhenLastWindowCloses)
            }
            Section("Sound") {
                Toggle("Play the device’s sound on this Mac", isOn: $settings.prefs.playAudio)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
