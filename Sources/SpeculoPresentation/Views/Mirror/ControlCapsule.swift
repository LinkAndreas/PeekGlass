import SwiftUI

/// The shared look of the controls drawn over the screen: one near-opaque dark capsule per
/// group, so no text or icon on the device shows through and competes with the controls, and
/// a soft shadow that sets it off bright screens.
struct ControlCapsule: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(4)
            .background(Capsule().fill(.black.opacity(0.8)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.16), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.3), radius: 8, y: 2)
    }
}
