import SwiftUI
import PeekGlassShared

/// Where screenshots and recordings go, and what happens when one is taken.
struct SavingSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section(L10n.Settings.screenshots) {
                FolderSetting(title: L10n.Settings.saveTo, folder: $settings.prefs.screenshotFolder,
                              standardURL: HomeFolders.pictures)
                Toggle(isOn: $settings.prefs.copyScreenshotWhenSaving) {
                    Text(L10n.Settings.copyToClipboard)
                    Text(L10n.Settings.copyFooter)
                }
                Toggle(L10n.Settings.shutterSound, isOn: $settings.prefs.playScreenshotSound)
            }
            Section(L10n.Settings.recordings) {
                FolderSetting(title: L10n.Settings.saveTo, folder: $settings.prefs.recordingFolder,
                              standardURL: HomeFolders.movies)
            }
        }
        .modifier(SettingsForm())
    }
}
