import SwiftUI
import PeekGlassDomain

/// The shutter sound switch, with a button that plays the sound so it can be heard first.
struct ShutterSoundRow: View {
    @Binding var isOn: Bool
    let shutter: CaptureFeedback?

    var body: some View {
        LabeledContent(L10n.Settings.shutterSound) {
            HStack(spacing: 12) {
                if let shutter {
                    Button(L10n.Settings.hearShutter, systemImage: "play.fill") { shutter.play() }
                        .labelStyle(.iconOnly)
                        .help(L10n.Settings.hearShutter)
                }
                Toggle(L10n.Settings.shutterSound, isOn: $isOn)
                    .labelsHidden()
                    .toggleStyle(.switch)
            }
        }
    }
}
