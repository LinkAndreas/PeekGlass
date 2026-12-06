import SwiftUI
import SpeculoDomain

/// An icon button for the controls drawn over the device screen.
struct HoverButton: View {
    let symbol: String
    let label: String
    let help: String
    var tint: Color = .white
    var size: CGFloat = 30
    let action: () -> Void

    @State private var hovering = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundStyle(tint.opacity(isEnabled ? 1 : 0.35))
                .frame(width: size, height: size)
                .background(Circle().fill(.white.opacity(hovering && isEnabled ? 0.16 : 0)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .help(help)
        .accessibilityLabel(label)
    }
}
