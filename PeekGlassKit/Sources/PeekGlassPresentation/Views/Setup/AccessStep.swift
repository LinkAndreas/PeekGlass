import SwiftUI
import PeekGlassDomain

/// Before mirroring: ask for access, or explain how to get it when asking isn't possible.
/// - Not asked: explain why, and ask.
/// - Asked, but macOS showed no prompt, or declined: send the user to System Settings.
/// - Restricted by whoever manages this Mac: say so; there's nothing the user can do here.
/// Returning from System Settings re-checks access (the app refreshes when it becomes active).
struct AccessStep: View {
    @Environment(DevicesViewModel.self) private var manager
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 28) {
            switch manager.access {
            case .undecided where !manager.requestWentUnanswered:
                StepHeader(
                    pose: .icon,
                    title: L10n.Setup.accessTitle,
                    message: L10n.Setup.accessMessage
                )
                Button {
                    Task { await manager.requestAccess() }
                } label: {
                    Text(manager.isRequestingAccess ? L10n.Setup.accessWaiting : L10n.Setup.accessContinue)
                        .frame(maxWidth: .infinity)
                }
                .modifier(ProminentButton())
                .keyboardShortcut(.defaultAction)
                .disabled(manager.isRequestingAccess)
            case .restricted:
                StepHeader(
                    pose: .icon,
                    title: L10n.Setup.restrictedTitle,
                    message: L10n.Setup.restrictedMessage
                )
            default:
                StepHeader(
                    pose: .icon,
                    title: L10n.Setup.allowTitle,
                    message: manager.access == .denied
                        ? L10n.Setup.allowDenied
                        : L10n.Setup.allowNotAsked
                )
                Button {
                    openURL(PrivacySettings.camera)
                } label: {
                    Text(L10n.Common.openSystemSettings).frame(maxWidth: .infinity)
                }
                .modifier(ProminentButton())
                .keyboardShortcut(.defaultAction)
            }
        }
        .transition(.opacity)
    }
}
