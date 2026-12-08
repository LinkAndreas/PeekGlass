import SwiftUI
import PeekGlassDomain

/// Camera access, explained before macOS asks. The microphone is asked for later, the first
/// time a device's sound plays. When asking isn't possible (it was declined, or macOS showed no
/// prompt), the footer offers System Settings instead, and the window moves on by itself once
/// access is turned on there.
struct AccessPage: View {
    @Environment(DevicesViewModel.self) private var manager

    var body: some View {
        OnboardingPage(title: title, message: message) {
            AccessIllustration()
        } content: {
            switch manager.access {
            case .restricted:
                EmptyView()
            case .undecided where !manager.requestWentUnanswered:
                OnboardingNote(systemImage: "lock.fill", text: L10n.Onboarding.accessPrivacy)
            default:
                OnboardingNote(systemImage: "arrow.forward.circle.fill", text: L10n.Onboarding.accessReturns)
            }
        }
    }

    private var title: String {
        manager.access == .restricted ? L10n.Setup.restrictedTitle : L10n.Setup.allowTitle
    }

    private var message: String {
        switch manager.access {
        case .restricted: L10n.Setup.restrictedMessage
        case .denied: L10n.Setup.allowDenied
        default: manager.requestWentUnanswered ? L10n.Setup.allowNotAsked : L10n.Setup.accessMessage
        }
    }
}
