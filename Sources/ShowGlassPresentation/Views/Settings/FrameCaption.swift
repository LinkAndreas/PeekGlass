import SwiftUI
import ShowGlassDomain

/// The chosen frame's name in small type under the swatches.
struct FrameCaption: View {
    let frame: FrameStyle
    /// A finish under the pointer, named instead of the chosen one.
    let hovered: FrameStyle?

    var body: some View {
        HStack(spacing: 6) {
            Text((hovered ?? frame).title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(minHeight: 18)
        .padding(.trailing, 3)
    }
}
