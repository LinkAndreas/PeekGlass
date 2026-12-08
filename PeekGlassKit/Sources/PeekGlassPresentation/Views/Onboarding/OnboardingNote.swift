import SwiftUI

/// A short reassurance under a page's message, on a soft card.
struct OnboardingNote: View {
    let systemImage: String
    let text: String

    var body: some View {
        Label {
            Text(text).fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(systemName: systemImage).foregroundStyle(Brand.accent)
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Brand.card, in: .rect(cornerRadius: 14, style: .continuous))
        .frame(maxWidth: 448)
    }
}
