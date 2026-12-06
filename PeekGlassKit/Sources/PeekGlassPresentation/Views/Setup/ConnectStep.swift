import SwiftUI
import PeekGlassDomain

/// Waiting for a device. A hint appears only if nothing shows up for a while.
struct ConnectStep: View {
    @State private var showHint = false

    var body: some View {
        VStack(spacing: 24) {
            StepHeader(pose: .waiting,
                       title: L10n.Setup.connectTitle,
                       message: L10n.Setup.connectMessage)

            Text(L10n.Setup.connectHint)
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
