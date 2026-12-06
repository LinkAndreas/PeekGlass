import SwiftUI

/// The Settings window (Speculo › Settings…, ⌘,). Changes apply immediately; it opens on the
/// tab used last.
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
            DeviceSettingsTab(settings: settings)
                .tabItem { Label("Device", systemImage: "iphone") }
                .tag(SettingsTab.device)
            CapturesSettingsTab(settings: settings)
                .tabItem { Label("Captures", systemImage: "photo.on.rectangle") }
                .tag(SettingsTab.captures)
            SavingSettingsTab(settings: settings)
                .tabItem { Label("Saving", systemImage: "folder") }
                .tag(SettingsTab.saving)
        }
        .frame(width: 520)
        .fixedSize(horizontal: false, vertical: true)
    }
}
