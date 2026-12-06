import SwiftUI

/// The Settings window (ShowGlass › Settings…, ⌘,). One topic per tab; changes apply
/// immediately; it opens on the tab used last.
public struct SettingsView: View {
    let settings: AppSettings
    @AppStorage("settings.tab") private var lastTab = SettingsTab.general
    /// Starts on General and switches to the remembered tab once shown: a tab restored before
    /// the window appears shows its content but leaves General highlighted in the toolbar.
    @State private var tab = SettingsTab.general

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
            SavingSettingsTab(settings: settings)
                .tabItem { Label("Saving", systemImage: "folder") }
                .tag(SettingsTab.saving)
        }
        .frame(width: 580)
        .task { tab = lastTab }
        .onChange(of: tab) { lastTab = tab }
        .fixedSize(horizontal: false, vertical: true)
    }
}
