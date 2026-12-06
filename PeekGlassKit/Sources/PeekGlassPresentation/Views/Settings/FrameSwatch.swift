import SwiftUI

/// One frame finish: a small circle with a ring when selected, like the accent colors in
/// System Settings.
struct FrameSwatch<Fill: View>: View {
    let title: String
    let isSelected: Bool
    let select: () -> Void
    @ViewBuilder let fill: () -> Fill

    var body: some View {
        Button(action: select) {
            fill()
                .frame(width: 20, height: 20)
                .clipShape(Circle())
                .overlay { Circle().strokeBorder(.primary.opacity(0.15), lineWidth: 0.5) }
                .padding(3)
                .overlay { Circle().strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2) }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
