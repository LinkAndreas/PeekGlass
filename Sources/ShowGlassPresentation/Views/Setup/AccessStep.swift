import SwiftUI
import ShowGlassDomain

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
                    title: "Mirror Your iPhone or iPad",
                    message: "macOS delivers your device’s screen and sound like a camera and microphone. Your Mac’s own camera stays off."
                )
                Button {
                    Task { await manager.requestAccess() }
                } label: {
                    Text(manager.isRequestingAccess ? "Waiting for Your Answer…" : "Continue")
                        .frame(maxWidth: .infinity)
                }
                .modifier(ProminentButton())
                .keyboardShortcut(.defaultAction)
                .disabled(manager.isRequestingAccess)
            case .restricted:
                StepHeader(
                    pose: .icon,
                    title: "Access Is Restricted",
                    message: "This Mac’s settings don’t let apps use the camera. Ask the person who manages it."
                )
            default:
                StepHeader(
                    pose: .icon,
                    title: "Allow Access",
                    message: manager.access == .denied
                        ? "Turn on ShowGlass under Camera and Microphone in Privacy & Security."
                        : "macOS didn’t ask for access. Turn on ShowGlass under Camera and Microphone in Privacy & Security."
                )
                Button {
                    openURL(PrivacySettings.camera)
                } label: {
                    Text("Open System Settings").frame(maxWidth: .infinity)
                }
                .modifier(ProminentButton())
                .keyboardShortcut(.defaultAction)
            }
        }
        .transition(.opacity)
    }
}
