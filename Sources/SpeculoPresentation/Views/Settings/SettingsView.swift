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
            CaptureSettingsTab(settings: settings)
                .tabItem { Label("Capture", systemImage: "camera.viewfinder") }
                .tag(SettingsTab.capture)
        }
        .frame(width: 500)
        .fixedSize(horizontal: false, vertical: true)
    }
}
