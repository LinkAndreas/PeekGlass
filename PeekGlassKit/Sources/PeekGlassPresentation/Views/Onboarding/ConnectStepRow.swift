import SwiftUI

/// One numbered step towards connecting: the number in a tinted circle, a short title and a line under it.
struct ConnectStepRow: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Text(number, format: .number)
                .font(.callout.weight(.semibold).monospacedDigit())
                .foregroundStyle(Brand.accent)
                .frame(width: 28, height: 28)
                .background(Brand.accent.opacity(0.15), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        }
        .accessibilityElement(children: .combine)
    }
}
