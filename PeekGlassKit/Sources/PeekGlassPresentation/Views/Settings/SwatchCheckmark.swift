import SwiftUI

/// The check mark on a chosen swatch.
struct SwatchCheckmark: View {
    let ink: Color

    var body: some View {
        Image(systemName: "checkmark")
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(ink)
            .shadow(color: .black.opacity(ink == .white ? 0.35 : 0), radius: 1)
            .transition(.scale.combined(with: .opacity))
            .accessibilityHidden(true)
    }
}
