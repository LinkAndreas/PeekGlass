import SwiftUI

/// The look of a button drawn over the device screen: a round 30-point target that lightens
/// under the pointer and dims while pressed, so every click visibly lands.
struct OverlayButtonStyle: ButtonStyle {
    var tint: Color = .white
    var size: CGFloat = 30

    @Environment(\.isEnabled) private var isEnabled
    @State private var hovering = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.45, weight: .semibold))
            .foregroundStyle(tint.opacity(isEnabled ? 1 : 0.35))
            .frame(width: size, height: size)
            .background(Circle().fill(.white.opacity(highlight(pressed: configuration.isPressed))))
            .scaleEffect(configuration.isPressed && isEnabled ? 0.92 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
            .contentShape(Circle())
            .onHover { hovering = $0 }
    }

    private func highlight(pressed: Bool) -> Double {
        guard isEnabled else { return 0 }
        if pressed { return 0.28 }
        return hovering ? 0.16 : 0
    }
}
