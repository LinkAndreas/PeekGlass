import SwiftUI

/// The Settings window (Speculo › Settings…, ⌘,). One topic per tab; changes apply
/// immediately; it opens on the tab used last.
public struct SettingsView: View {
    let settings: AppSettings
    @AppStorage("settings.tab") private var tab = SettingsTab.general

    public init(settings: AppSettings) {
        self.settings = settings
    }

    public var body: some View {
        TabView(selection: $tab) {
            GeneralSettingsTab(settings: settings)
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(SettingsTab.general)
            AppearanceSettingsTab(settings: settings)
                .tabItem { Label("Appearance", systemImage: "iphone") }
                .tag(SettingsTab.appearance)
            CapturesSettingsTab(settings: settings)
                .tabItem { Label("Captures", systemImage: "camera") }
                .tag(SettingsTab.captures)
            StatusBarSettingsTab(settings: settings)
                .tabItem { Label("Status Bar", systemImage: "cellularbars") }
                .tag(SettingsTab.statusBar)
            SavingSettingsTab(settings: settings)
                .tabItem { Label("Saving", systemImage: "folder") }
                .tag(SettingsTab.saving)
        }
        .frame(width: 580)
        .fixedSize(horizontal: false, vertical: true)
    }
}
