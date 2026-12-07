import SwiftUI

/// Swatches grow a little under the pointer and sink while pressed; with Reduce Motion they
/// stay put. A disabled swatch fades.
struct SwatchButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(scale(pressed: configuration.isPressed))
            .opacity(isEnabled ? 1 : 0.45)
            .onHover { isHovered = $0 }
            .animation(.snappy(duration: 0.15), value: isHovered)
            .animation(.snappy(duration: 0.1), value: configuration.isPressed)
    }

    private func scale(pressed: Bool) -> CGFloat {
        guard !reduceMotion, isEnabled else { return 1 }
        if pressed { return 0.92 }
        return isHovered ? 1.12 : 1
    }
}
