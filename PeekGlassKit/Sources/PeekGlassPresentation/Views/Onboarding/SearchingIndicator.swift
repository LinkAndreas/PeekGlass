import SwiftUI

/// A small spinner and "Looking for…": the app is listening for a device.
struct SearchingIndicator: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
            Text(L10n.Onboarding.searching)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
