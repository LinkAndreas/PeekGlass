import SwiftUI

/// One background choice: a small rounded square with a ring when selected, like the accent
/// colors in System Settings.
struct BackgroundSwatch<Content: View>: View {
    let title: String
    let isSelected: Bool
    let select: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        Button(action: select) {
            content()
                .frame(width: 20, height: 20)
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .strokeBorder(.primary.opacity(0.12), lineWidth: 0.5)
                }
                .padding(3)
                .overlay {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
