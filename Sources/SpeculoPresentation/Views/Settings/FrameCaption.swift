import SwiftUI
import SpeculoDomain

/// The chosen frame's name in small type under the swatches, with a color well for a custom color.
struct FrameCaption: View {
    let frame: FrameStyle
    @Binding var customColor: RGBA

    var body: some View {
        HStack(spacing: 6) {
            if frame == .custom {
                ColorPicker("Frame color", selection: Binding(
                    get: { customColor.color },
                    set: { customColor = RGBA($0) }
                ), supportsOpacity: false)
                .labelsHidden()
                .controlSize(.small)
            }
            Text(frame.title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 18)
        .padding(.trailing, 3)
    }
}
