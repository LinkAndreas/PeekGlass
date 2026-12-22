import SwiftUI
import PeekGlassDomain
import PeekGlassShared

/// Where screenshots and recordings go, the recordings' format, and what happens right after a screenshot.
struct SavingSettingsTab: View {
    let settings: AppSettings
    /// Plays the shutter sound on request, so it can be heard before it is turned on.
    let shutter: CaptureFeedback?
    /// The Desktop, once allowed, is where captures go unless another folder is chosen.
    let desktop: DesktopAccess?

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section(L10n.Settings.screenshotsFolder) {
                FolderSetting(folder: $settings.prefs.screenshotFolder, standardURL: desktop?.grantedFolder ?? HomeFolders.pictures)
            }
            Section(L10n.Settings.recordingsFolder) {
                FolderSetting(folder: $settings.prefs.recordingFolder, standardURL: desktop?.grantedFolder ?? HomeFolders.movies)
            }
            Section {
                RecordingFormatPicker(format: $settings.prefs.recordingFormat)
            }
            Section(L10n.Settings.afterScreenshot) {
                Toggle(isOn: $settings.prefs.copyScreenshotWhenSaving) {
                    Text(L10n.Settings.copyToClipboard)
                    Text(L10n.Settings.copyFooter)
                }
                ShutterSoundRow(isOn: $settings.prefs.playScreenshotSound, shutter: shutter)
            }
        }
        .modifier(SettingsForm())
    }
}
