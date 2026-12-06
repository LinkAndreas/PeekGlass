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
                    Text("If this is off, open it from the Window menu.")
                }
                Toggle("Bring Speculo to the front", isOn: $settings.prefs.bringToFrontOnConnect)
            }
            Section("Windows") {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("To change this for one window, choose Device > Keep on Top.")
                }
                Toggle("Quit when the last window is closed", isOn: $settings.prefs.quitWhenLastWindowCloses)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
