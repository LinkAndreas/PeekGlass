import SwiftUI

/// The shared look of the controls drawn over the screen: one dark capsule per group, with a
/// soft shadow that keeps it legible on bright screens. A plain translucent fill: a material
/// would re-blur the live video on every frame.
struct ControlCapsule: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.6)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.25), radius: 6, y: 2)
    }
}
