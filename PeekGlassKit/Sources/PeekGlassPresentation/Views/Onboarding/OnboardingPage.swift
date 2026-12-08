import SwiftUI

/// The layout every welcome page shares: a picture, a title, one or two sentences, and what the
/// page adds below them, centered with room around it.
struct OnboardingPage<Art: View, Content: View>: View {
    let title: String
    let message: String
    @ViewBuilder let art: () -> Art
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) {
            art()
                .frame(height: 160)
            Text(title)
                .font(.largeTitle.weight(.bold))
                .multilineTextAlignment(.center)
                .padding(.top, 28)
            Text(message)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: 420)
                .padding(.top, 10)
            content()
                .padding(.top, 32)
        }
        .frame(maxWidth: .infinity)
    }
}
