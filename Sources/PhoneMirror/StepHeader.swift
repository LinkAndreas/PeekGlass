import SwiftUI

/// Large symbol, title and one sentence: the top of every Devices screen.
struct StepHeader: View {
    let symbol: String
    let title: String
    let message: String
    var pulsing = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 54, weight: .thin))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse, options: .repeating, isActive: pulsing && !reduceMotion)
                .frame(height: 72)
                .accessibilityHidden(true)
            Text(title)
                .font(.system(.title2, design: .rounded, weight: .semibold))
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}
