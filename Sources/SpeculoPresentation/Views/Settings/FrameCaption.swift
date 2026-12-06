import SwiftUI
import SpeculoDomain

/// A row naming the chosen frame, with a color well for a custom color.
struct FrameCaption: View {
    let frame: FrameStyle
    @Binding var customColor: RGBA

    var body: some View {
        LabeledContent("Finish") {
            HStack(spacing: 8) {
                Text(frame.title)
                    .foregroundStyle(.secondary)
                if frame == .custom {
                    ColorPicker("Frame color", selection: Binding(
                        get: { customColor.color },
                        set: { customColor = RGBA($0) }
                    ), supportsOpacity: false)
                    .labelsHidden()
                }
            }
        }
    }
}
