import SwiftUI
import PeekGlassDomain

/// The bottom of the welcome window: where you are, and the one thing to do next.
struct OnboardingFooter: View {
    let step: OnboardingStep
    /// Shows the page dots. Without them, the footer's content is centered.
    let showsProgress: Bool
    let next: () -> Void

    @Environment(DevicesViewModel.self) private var manager
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack {
            if showsProgress {
                PageDots(count: OnboardingStep.allCases.count, current: step.rawValue)
            }
            Spacer()
            switch step {
            case .welcome:
                Button(L10n.Setup.accessContinue, action: next)
                    .modifier(OnboardingButton())
            case .access:
                switch manager.access {
                case .restricted:
                    EmptyView()
                case .undecided where !manager.requestWentUnanswered:
                    Button(manager.isRequestingAccess ? L10n.Setup.accessWaiting : L10n.Setup.accessContinue) {
                        Task { await manager.requestAccess() }
                    }
                    .modifier(OnboardingButton())
                    .disabled(manager.isRequestingAccess)
                default:
                    Button(L10n.Common.openSystemSettings) { openURL(PrivacySettings.camera) }
                        .modifier(OnboardingButton())
                }
            case .connect:
                SearchingIndicator()
            }
            if !showsProgress {
                Spacer()
            }
        }
        .frame(height: 44)
        .animation(.smooth(duration: 0.3), value: step)
    }
}
