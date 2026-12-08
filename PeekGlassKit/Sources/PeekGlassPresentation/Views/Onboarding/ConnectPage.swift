import SwiftUI

/// Waiting for a device, with the three things it takes. The window hands over to the device's
/// own window as soon as one connects. A hint appears only if nothing shows up for a while.
struct ConnectPage: View {
    @State private var showHint = false

    var body: some View {
        OnboardingPage(title: L10n.Setup.connectTitle, message: L10n.Onboarding.connectMessage) {
            AppIconMark(floats: true)
        } content: {
            VStack(spacing: 28) {
                VStack(alignment: .leading, spacing: 18) {
                    ConnectStepRow(number: 1, title: L10n.Onboarding.plugTitle, detail: L10n.Onboarding.plugDetail)
                    ConnectStepRow(number: 2, title: L10n.Onboarding.unlockTitle, detail: L10n.Onboarding.unlockDetail)
                    ConnectStepRow(number: 3, title: L10n.Onboarding.trustTitle, detail: L10n.Onboarding.trustDetail)
                }
                .frame(maxWidth: 380, alignment: .leading)
                Text(L10n.Setup.connectHint)
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .multilineTextAlignment(.center)
                    .opacity(showHint ? 1 : 0)
                    .accessibilityHidden(!showHint)
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(10))
            withAnimation(.easeIn(duration: 0.4)) { showHint = true }
        }
    }
}
