import SwiftUI
import SpeculoDomain

/// The four things you do with a mirror: record, capture, listen, keep it in view.
struct HoverControls: View {
    let mirror: MirrorViewModel
    let window: WindowController
    let settings: AppSettings

    var body: some View {
        HStack(spacing: 2) {
            HoverButton(symbol: mirror.isRecording ? "stop.fill" : "record.circle",
                        label: mirror.isRecording ? "Stop Recording" : "Start Recording",
                        help: mirror.isRecording ? "Stop Recording  ⌘R" : "Record  ⌘R",
                        tint: mirror.isRecording ? .red : .white) {
                mirror.toggleRecording(prefs: settings.prefs)
            }
            .disabled(!mirror.canCapture && !mirror.isRecording)

            HoverButton(symbol: "camera", label: "Save Screenshot", help: "Screenshot  ⌘S") {
                mirror.saveScreenshot(prefs: settings.prefs)
            }
            .disabled(!mirror.canCapture)

            HoverButton(symbol: settings.prefs.playAudio ? "speaker.wave.2.fill" : "speaker.slash.fill",
                        label: settings.prefs.playAudio ? "Mute" : "Unmute",
                        help: settings.prefs.playAudio ? "Mute  ⇧⌘M" : "Unmute  ⇧⌘M") {
                settings.prefs.playAudio.toggle()
            }

            HoverButton(symbol: window.isPinned ? "pin.fill" : "pin",
                        label: window.isPinned ? "Stop Keeping on Top" : "Keep on Top",
                        help: "Keep on Top  ⌥⌘T") {
                window.togglePin()
            }
        }
        .padding(4)
        // A plain translucent fill: a material would re-blur the live video on every frame.
        .background(Capsule().fill(.black.opacity(0.55)))
        .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
    }
}
