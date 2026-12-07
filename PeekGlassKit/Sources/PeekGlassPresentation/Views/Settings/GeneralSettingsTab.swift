import SwiftUI

/// How PeekGlass behaves: what happens when a device connects, how windows act, and sound.
/// Each setting has a symbol, so the list can be scanned by eye. A setting that depends on
/// another stays in place, dimmed with the reason.
struct GeneralSettingsTab: View {
    let settings: AppSettings
    @Environment(DevicesViewModel.self) private var devices
    @Environment(\.openURL) private var openURL

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        Form {
            Section(L10n.Settings.whenConnects) {
                Toggle(isOn: $settings.prefs.openWindowsAutomatically) {
                    Label {
                        Text(L10n.Settings.openAutomatically)
                        Text(L10n.Settings.openAutomaticallyFooter)
                    } icon: {
                        SettingsIcon(systemImage: "macwindow", color: .blue)
                    }
                }
                Toggle(isOn: bringToFront) {
                    Label {
                        Text(L10n.Settings.bringToFront)
                        Text(prefs.openWindowsAutomatically ? L10n.Settings.bringToFrontFooter
                                                            : L10n.Settings.bringToFrontNeedsOpen)
                    } icon: {
                        SettingsIcon(systemImage: "macwindow.on.rectangle", color: .indigo)
                    }
                }
                .disabled(!prefs.openWindowsAutomatically)
            }
            Section(L10n.Settings.windows) {
                Toggle(isOn: $settings.prefs.keepNewWindowsOnTop) {
                    Label {
                        Text(L10n.Settings.keepOnTop)
                        Text(L10n.Settings.keepOnTopFooter)
                    } icon: {
                        SettingsIcon(systemImage: "pin.fill", color: .orange)
                    }
                }
                Toggle(isOn: $settings.prefs.quitWhenLastWindowCloses) {
                    Label {
                        Text(L10n.Settings.quitWhenClosed)
                        Text(L10n.Settings.quitWhenClosedFooter)
                    } icon: {
                        SettingsIcon(systemImage: "power", color: .gray)
                    }
                }
            }
            Section(L10n.Settings.sound) {
                Toggle(isOn: playSound) {
                    Label {
                        Text(L10n.Settings.playSound)
                        Text(L10n.Settings.soundFooter)
                    } icon: {
                        SettingsIcon(systemImage: "speaker.wave.2.fill", color: .pink)
                    }
                }
                .disabled(isSoundBlocked)
                switch devices.soundAccess {
                case .denied:
                    StatusRow(title: L10n.Settings.microphoneOff, message: L10n.Settings.soundDenied,
                              action: (L10n.Common.openSystemSettings, { openURL(PrivacySettings.microphone) }))
                case .restricted:
                    StatusRow(title: L10n.Settings.microphoneOff, message: L10n.Settings.soundRestricted)
                default:
                    EmptyView()
                }
            }
        }
        .modifier(SettingsForm())
    }

    /// Off while windows don't open on their own: there is nothing to bring forward then.
    private var bringToFront: Binding<Bool> {
        Binding {
            settings.prefs.openWindowsAutomatically && settings.prefs.bringToFrontOnConnect
        } set: {
            settings.prefs.bringToFrontOnConnect = $0
        }
    }

    /// Shows off while the microphone is blocked, without forgetting the choice.
    private var playSound: Binding<Bool> {
        Binding {
            settings.prefs.playAudio && !isSoundBlocked
        } set: {
            settings.prefs.playAudio = $0
        }
    }

    private var isSoundBlocked: Bool {
        devices.soundAccess == .denied || devices.soundAccess == .restricted
    }
}
