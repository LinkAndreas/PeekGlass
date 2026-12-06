import SwiftUI

/// Where screenshots and recordings go, and what happens when one is taken.
struct SavingSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Screenshots") {
                FolderSetting(title: "Save to", folder: $settings.prefs.screenshotFolder,
                              standard: .desktopDirectory)
                Toggle("Also copy to the clipboard", isOn: $settings.prefs.copyScreenshotWhenSaving)
                Toggle("Play shutter sound", isOn: $settings.prefs.playScreenshotSound)
            }
            Section("Screen Recordings") {
                FolderSetting(title: "Save to", folder: $settings.prefs.recordingFolder,
                              standard: .desktopDirectory)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
