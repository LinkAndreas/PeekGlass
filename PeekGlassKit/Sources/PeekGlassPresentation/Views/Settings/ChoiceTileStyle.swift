import SwiftUI

/// A choice shown as a picture with a short name under it, for choices that are about shape or
/// place. Chosen: an accent border, a light tint and the name in the accent color. Disabled, it fades
/// and a choice shows in gray, like a disabled system control, so it doesn't look active.
struct ChoiceTileStyle: ButtonStyle {
    let isSelected: Bool
    var height: CGFloat = 64
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
        let accent = isEnabled ? Color.accentColor : Color.primary.opacity(0.5)
        configuration.label
            .font(.caption.weight(isSelected ? .semibold : .regular))
            .foregroundStyle(isSelected ? accent : .secondary)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background {
                shape.fill(isSelected ? accent.opacity(0.1)
                           : Color.primary.opacity(configuration.isPressed ? 0.08 : isHovered ? 0.05 : 0.025))
            }
            .overlay {
                shape.strokeBorder(isSelected ? accent : Color.primary.opacity(isHovered ? 0.3 : 0.15),
                                   lineWidth: isSelected ? 2 : 1)
            }
            .contentShape(shape)
            .opacity(isEnabled ? 1 : 0.45)
            .onHover { isHovered = isEnabled && $0 }
            .animation(.snappy(duration: 0.15), value: isHovered)
            .animation(.snappy(duration: 0.2), value: isSelected)
    }
}
