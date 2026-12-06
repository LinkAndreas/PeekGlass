import SwiftUI

/// The one main action on a setup or status screen: the system's large prominent Liquid Glass
/// capsule, which brings the native hover glow and press feedback.
struct ProminentButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.extraLarge)
            .tint(Brand.accent)
    }
}
