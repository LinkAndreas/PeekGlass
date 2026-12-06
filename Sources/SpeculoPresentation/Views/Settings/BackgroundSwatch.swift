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
                .frame(width: 26, height: 26)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(.primary.opacity(0.12), lineWidth: 0.5)
                }
                .padding(3)
                .overlay {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2.5)
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
