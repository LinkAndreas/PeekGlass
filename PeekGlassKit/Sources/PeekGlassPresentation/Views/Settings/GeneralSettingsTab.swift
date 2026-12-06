import SwiftUI

/// How PeekGlass behaves: what happens when a device connects, how windows act, and sound.
struct GeneralSettingsTab: View {
    let settings: AppSettings
    @Environment(DevicesViewModel.self) private var devices
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section(L10n.Settings.whenConnects) {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Text(L10n.Settings.openAutomatically)
                    Text(L10n.Settings.openAutomaticallyFooter)
                }
                Toggle(isOn: $settings.prefs.bringToFrontOnConnect) {
                    Text(L10n.Settings.bringToFront)
                    Text(L10n.Settings.bringToFrontFooter)
                }
            }
            Section(L10n.Settings.windows) {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Text(L10n.Settings.keepOnTop)
                    Text(L10n.Settings.keepOnTopFooter)
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Text(L10n.Settings.quitWhenClosed)
                    Text(L10n.Settings.quitWhenClosedFooter)
                }
            }
            Section(L10n.Settings.sound) {
                Toggle(isOn: $settings.prefs.playAudio) {
                    Text(L10n.Settings.playSound)
                    switch devices.soundAccess {
                    case .denied: Text(L10n.Settings.soundDenied)
                    case .restricted: Text(L10n.Settings.soundRestricted)
                    default: Text(L10n.Settings.soundFooter)
                    }
                }
                if devices.soundAccess == .denied {
                    LabeledContent(L10n.Settings.microphoneOff) {
                        Button(L10n.Common.openSystemSettings) { openURL(PrivacySettings.microphone) }
                    }
                }
            }
        }
        .modifier(SettingsForm())
    }
}
