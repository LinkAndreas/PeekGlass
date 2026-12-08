import SwiftUI

/// The welcome window's main action: the system's prominent Liquid Glass capsule, the default
/// button, so Return presses it.
struct OnboardingButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(Brand.accent)
            .keyboardShortcut(.defaultAction)
    }
}
