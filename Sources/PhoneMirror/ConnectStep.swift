import SwiftUI

/// Waiting for a device. A hint appears only if nothing shows up for a while.
struct ConnectStep: View {
    @State private var showHint = false

    var body: some View {
        VStack(spacing: 24) {
            StepHeader(symbol: "cable.connector",
                       title: "Connect Your iPhone",
                       message: "Plug it in with a cable, unlock it and tap Trust.",
                       pulsing: true)

            Text("Still nothing? Try another cable. Some only charge.")
                .font(.callout)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .opacity(showHint ? 1 : 0)
                .accessibilityHidden(!showHint)
        }
        .transition(.opacity)
        .task {
            try? await Task.sleep(for: .seconds(10))
            withAnimation(.easeIn(duration: 0.4)) { showHint = true }
        }
    }
}
