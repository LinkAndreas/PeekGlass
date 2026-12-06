import SwiftUI
import SpeculoDomain

/// The status bar in screenshots and recordings: the device's own, or a custom one set up
/// here, with a live preview at the top.
struct StatusBarSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        Form {
            Section {
                PreviewRow {
                    StatusBarPreview(content: prefs.overridesStatusBar ? prefs.statusBar : nil)
                }
                Picker(selection: $settings.prefs.overridesStatusBar) {
                    Text("As on Device").tag(false)
                    Text("Custom").tag(true)
                } label: {
                    Text("In screenshots and recordings")
                    Text("The window always shows the device’s own status bar.")
                }
            }
            if prefs.overridesStatusBar {
                StatusBarCustomSections(statusBar: $settings.prefs.statusBar)
            }
        }
        .modifier(SettingsForm())
        .animation(.snappy, value: prefs.overridesStatusBar)
    }
}
