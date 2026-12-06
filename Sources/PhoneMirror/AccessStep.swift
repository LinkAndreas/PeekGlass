import AppKit
import SwiftUI

/// First launch: ask for access, or explain how to grant it after it was declined.
struct AccessStep: View {
    @Environment(DeviceManager.self) private var manager

    var body: some View {
        let undecided = manager.authorization == .notDetermined

        VStack(spacing: 28) {
            StepHeader(
                symbol: "iphone",
                title: undecided ? "Mirror Your iPhone" : "Allow Access",
                message: undecided
                    ? "macOS delivers your iPhone’s screen and sound like a camera and microphone. Your Mac’s own camera stays off."
                    : "Turn on Phone Mirror under Camera and Microphone in Privacy & Security."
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
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!)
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
