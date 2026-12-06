import SwiftUI

/// The one main action on a setup or status screen: a large, rounded, tinted button in
/// Liquid Glass where available, a capsule-shaped prominent button before macOS 26.
struct ProminentButton: ViewModifier {
    func body(content: Content) -> some View {
        let styled = content
            .font(.title3.weight(.semibold))
            .controlSize(.extraLarge)
            .buttonBorderShape(.capsule)
        if #available(macOS 26, *) {
            styled.buttonStyle(.glassProminent)
        } else {
            styled.buttonStyle(.borderedProminent)
        }
    }
}
