import SwiftUI

/// Where you are among the welcome pages: the current one is a longer accent capsule.
struct PageDots: View {
    let count: Int
    let current: Int

    var body: some View {
        HStack(spacing: 7) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Brand.accent : Color.secondary.opacity(0.3))
                    .frame(width: index == current ? 20 : 7, height: 7)
            }
        }
        .animation(.snappy(duration: 0.35), value: current)
        .accessibilityElement()
        .accessibilityLabel(L10n.Onboarding.page(current + 1, of: count))
    }
}
