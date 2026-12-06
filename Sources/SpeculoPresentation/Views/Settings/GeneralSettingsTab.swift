import SwiftUI

/// How windows open and behave.
struct GeneralSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text("Open a window when a device connects")
                    Text("When off, open a device’s window from the Window menu.")
                }
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text("Keep new windows on top")
                    Text("Change it for one window with Device › Keep on Top.")
                }
            }
        }
        .formStyle(.grouped)
    }
}
