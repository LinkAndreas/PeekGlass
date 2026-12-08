import SwiftUI

/// What PeekGlass does, in three lines.
struct WelcomePage: View {
    var body: some View {
        OnboardingPage(title: L10n.Onboarding.welcomeTitle, message: L10n.Onboarding.welcomeMessage) {
            AppIconMark()
        } content: {
            VStack(alignment: .leading, spacing: 20) {
                FeatureRow(systemImage: "cable.connector", color: Brand.accent,
                           title: L10n.Onboarding.cableTitle, detail: L10n.Onboarding.cableDetail)
                FeatureRow(systemImage: "camera.viewfinder", color: Brand.amber,
                           title: L10n.Onboarding.captureTitle, detail: L10n.Onboarding.captureDetail)
                FeatureRow(systemImage: "lock.shield.fill", color: .green,
                           title: L10n.Onboarding.privateTitle, detail: L10n.Onboarding.privateDetail)
            }
            .frame(maxWidth: 380, alignment: .leading)
        }
    }
}
