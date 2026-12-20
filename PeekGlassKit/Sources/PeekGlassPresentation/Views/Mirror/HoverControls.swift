import SwiftUI
import PeekGlassDomain

/// The four things you do with a mirror, in two groups: capture (record, screenshot) and
/// how the mirror behaves (sound, keep on top).
struct HoverControls: View {
    let mirror: MirrorViewModel
    let window: WindowController
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 2) {
            HoverButton(symbol: mirror.isRecording ? "stop.fill" : "record.circle",
                        label: mirror.isRecording ? L10n.Menu.stopRecording : L10n.Menu.startRecording,
                        help: "\(mirror.isRecording ? L10n.Menu.stopRecording : L10n.Controls.record)  ⌘R",
                        unavailableHelp: L10n.Controls.unavailableUntilLive,
                        tint: mirror.isRecording ? .red : .white) {
                mirror.toggleRecording(prefs: settings.prefs)
            }
            .disabled(!mirror.canCapture && !mirror.isRecording)

            HoverButton(symbol: "camera", label: L10n.Menu.saveScreenshot,
                        help: "\(L10n.Menu.saveScreenshot)  ⌘S · \(L10n.Controls.rightClickToCopy)",
                        unavailableHelp: L10n.Controls.unavailableUntilLive) {
                mirror.saveScreenshot(prefs: settings.prefs)
            }
            .disabled(!mirror.canCapture)
            .contextMenu {
                Button(L10n.Menu.saveScreenshot) { mirror.saveScreenshot(prefs: settings.prefs) }
                Button(L10n.Menu.copyScreenshot) { mirror.copyScreenshot(prefs: settings.prefs) }
            }

            ControlDivider()

            HoverButton(symbol: settings.prefs.playAudio ? "speaker.wave.2.fill" : "speaker.slash.fill",
                        label: settings.prefs.playAudio ? L10n.Controls.mute : L10n.Controls.unmute,
                        help: "\(settings.prefs.playAudio ? L10n.Controls.mute : L10n.Controls.unmute)  ⇧⌘M") {
                settings.prefs.playAudio.toggle()
            }

            HoverButton(symbol: window.isPinned ? "pin.fill" : "pin",
                        label: window.isPinned ? L10n.Controls.stopKeepingOnTop : L10n.Menu.keepOnTop,
                        help: "\(window.isPinned ? L10n.Controls.stopKeepingOnTop : L10n.Menu.keepOnTop)  ⌥⌘T") {
                window.togglePin()
            }
        }
        .modifier(ControlCapsule())
    }
}
