import SwiftUI

/// The shared look of the controls drawn over the screen: one dark capsule per group.
/// A plain translucent fill: a material would re-blur the live video on every frame.
struct ControlCapsule: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(3)
            .background(Capsule().fill(.black.opacity(0.55)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
    }
}

