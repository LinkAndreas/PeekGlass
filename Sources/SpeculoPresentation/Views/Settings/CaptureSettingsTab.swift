import SwiftUI

/// What screenshots and recordings contain, and where they go.
struct CaptureSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                Toggle(isOn: $settings.prefs.includeFrameInCaptures) {
                    Text("Include the device frame")
                    Text("When off, screenshots and recordings show only the screen, even when the window has a frame.")
                }
            }
            Section("Screenshots  ⌘S") {
                FolderSetting(title: "Save to", folder: $settings.prefs.screenshotFolder,
                              standard: .desktopDirectory)
                Toggle("Also copy to the clipboard", isOn: $settings.prefs.copyScreenshotWhenSaving)
                Toggle("Play shutter sound", isOn: $settings.prefs.playScreenshotSound)
            }
            Section("Recordings  ⌘R") {
                FolderSetting(title: "Save to", folder: $settings.prefs.recordingFolder,
                              standard: .moviesDirectory)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
