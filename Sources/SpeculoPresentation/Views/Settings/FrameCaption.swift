import SwiftUI
import SpeculoDomain

/// The chosen frame's name in small type under the swatches, with a color well for a custom color.
struct FrameCaption: View {
    let frame: FrameStyle
    /// A finish under the pointer, named instead of the chosen one.
    let hovered: FrameStyle?
    @Binding var customColor: RGBA

    var body: some View {
        HStack(spacing: 6) {
            if frame == .custom && hovered == nil {
                ColorPicker("Frame color", selection: Binding(
                    get: { customColor.color },
                    set: { customColor = RGBA($0) }
                ), supportsOpacity: false)
                .labelsHidden()
                .controlSize(.small)
            }
            Text((hovered ?? frame).title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 18)
        .padding(.trailing, 3)
    }
}
