import SwiftUI

/// The capsule behind a badge on the device's screen. It has to stay legible over anything the
/// device shows, so it has a fill, a light edge that separates it from dark screens and a
/// shadow that lifts it off light ones. `tint` fills it solidly instead of dark glass.
struct BadgeBackground: ViewModifier {
    var tint: Color?

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background {
                if let tint {
                    Capsule().fill(tint)
                } else {
                    Capsule().fill(.ultraThinMaterial)
                    Capsule().fill(.black.opacity(0.72))
                }
            }
            .overlay(Capsule().strokeBorder(.white.opacity(0.22), lineWidth: 0.5))
            .shadow(color: .black.opacity(0.35), radius: 8, y: 2)
            .environment(\.colorScheme, .dark)
    }
}
