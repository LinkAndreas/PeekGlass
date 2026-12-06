import SwiftUI
import SpeculoDomain

/// One frame style: a thumbnail with a selection ring, and its name below.
struct FrameOption: View {
    let style: FrameStyle
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(spacing: 7) {
                FrameThumbnail(style: style)
                    .padding(5)
                    .overlay {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 3)
                    }
                Text(style.title)
                    .font(.callout)
                    .fontWeight(isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(style == .none ? "No frame" : "\(style.title) frame")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
