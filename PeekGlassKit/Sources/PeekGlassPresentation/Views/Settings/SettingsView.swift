import SwiftUI
import PeekGlassDomain

/// The Settings window (PeekGlass › Settings…, ⌘,). One topic per tab; changes apply
/// immediately; it opens on the tab used last.
public struct SettingsView: View {
    let settings: AppSettings
    let shutter: CaptureFeedback?
    let desktop: DesktopAccess?
    @AppStorage("settings.tab") private var lastTab = SettingsTab.general
    /// Starts on General and switches to the remembered tab once shown: a tab restored before
    /// the window appears shows its content but leaves General highlighted in the toolbar.
    @State private var tab = SettingsTab.general

    /// `shutter` plays the screenshot sound from the Saving tab, so it can be heard first;
    /// `desktop` tells it whether captures go to the Desktop.
    public init(settings: AppSettings, shutter: CaptureFeedback? = nil, desktop: DesktopAccess? = nil) {
        self.settings = settings
        self.shutter = shutter
        self.desktop = desktop
    }

    public var body: some View {
        TabView(selection: $tab) {
            GeneralSettingsTab(settings: settings)
                .tabItem { Label(L10n.Settings.tabGeneral, systemImage: "gearshape") }
                .tag(SettingsTab.general)
            DeviceSettingsTab(settings: settings)
                .tabItem { Label(L10n.Settings.tabDevice, systemImage: "iphone") }
                .tag(SettingsTab.device)
            CapturesSettingsTab(settings: settings)
                .tabItem { Label(L10n.Settings.tabCaptures, systemImage: "camera") }
                .tag(SettingsTab.captures)
            SavingSettingsTab(settings: settings, shutter: shutter, desktop: desktop)
                .tabItem { Label(L10n.Settings.tabSaving, systemImage: "folder") }
                .tag(SettingsTab.saving)
        }
        .frame(width: 720)
        .task { tab = lastTab }
        .onChange(of: tab) { lastTab = tab }
        .fixedSize(horizontal: false, vertical: true)
    }
}
