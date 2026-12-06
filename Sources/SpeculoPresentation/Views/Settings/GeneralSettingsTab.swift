import SwiftUI

/// What happens when devices connect, and how windows behave.
struct GeneralSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("When a Device Connects") {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text("Open its window")
                    Text("When off, open it from the Window menu.")
                }
                Toggle("Bring Speculo to the front", isOn: $settings.prefs.bringToFrontOnConnect)
            }
            Section("Windows") {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("Change it for one window with Device › Keep on Top (⌥⌘T).")
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Text("Quit when the last window closes")
                    Text("When off, Speculo keeps running and opens a window when a device connects.")
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
