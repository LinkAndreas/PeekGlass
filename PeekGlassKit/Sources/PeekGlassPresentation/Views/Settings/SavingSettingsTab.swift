import SwiftUI
import PeekGlassShared

/// Where screenshots and recordings go, and what happens when one is taken.
struct SavingSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Screenshots") {
                FolderSetting(title: "Save to", folder: $settings.prefs.screenshotFolder,
                              standardURL: HomeFolders.pictures)
                Toggle(isOn: $settings.prefs.copyScreenshotWhenSaving) {
                    Text("Copy to clipboard")
                    Text("Paste it anywhere right after you take it.")
                }
                Toggle("Play shutter sound", isOn: $settings.prefs.playScreenshotSound)
            }
            Section("Recordings") {
                FolderSetting(title: "Save to", folder: $settings.prefs.recordingFolder,
                              standardURL: HomeFolders.movies)
            }
        }
        .modifier(SettingsForm())
    }
}
