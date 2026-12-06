import SwiftUI
import SpeculoDomain

/// First launch: ask for access, or explain how to grant it after it was declined.
struct AccessStep: View {
    @Environment(DevicesViewModel.self) private var manager
    @Environment(\.openURL) private var openURL

    private static let privacySettings = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!

    var body: some View {
        let undecided = manager.access == .undecided

        VStack(spacing: 28) {
            StepHeader(
                pose: .icon,
                title: undecided ? "Mirror Your iPhone or iPad" : "Allow Access",
                message: undecided
                    ? "macOS delivers your device’s screen and sound like a camera and microphone. Your Mac’s own camera stays off."
                    : "Turn on Speculo under Camera and Microphone in Privacy & Security."
            )

            if undecided {
                Button {
                    Task { await manager.requestAccess() }
                } label: {
                    Text("Continue").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            } else {
                Button {
                    openURL(Self.privacySettings)
                } label: {
                    Text("Open System Settings").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.defaultAction)
            }
        }
        .transition(.opacity)
    }
}
