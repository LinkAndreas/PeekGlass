import SwiftUI

/// The Settings window (Speculo › Settings…, ⌘,).
public struct SettingsView: View {
    let settings: AppSettings

    public init(settings: AppSettings) {
        self.settings = settings
    }

    public var body: some View {
        TabView {
            GeneralSettingsTab(settings: settings)
                .tabItem { Label("General", systemImage: "gearshape") }
            MirroringSettingsTab(settings: settings)
                .tabItem { Label("Mirroring", systemImage: "iphone") }
            CaptureSettingsTab(settings: settings)
                .tabItem { Label("Capture", systemImage: "camera") }
        }
        .frame(width: 480)
        .fixedSize(horizontal: false, vertical: true)
    }
}
