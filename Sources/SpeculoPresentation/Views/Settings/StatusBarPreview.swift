import SwiftUI
import SpeculoDomain

/// The top of a phone's screen, large, with the custom status bar on it; without one it shows
/// the bar dimmed, as a placeholder for the device's own.
struct StatusBarPreview: View {
    /// The custom status bar, or `nil` for the device's own.
    let content: StatusBarOverride?

    private var shown: StatusBarOverride { content ?? StatusBarOverride() }

    var body: some View {
        ZStack {
            // A plain screen in the Mac's appearance, so only the status bar draws attention.
            UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34, style: .continuous)
                .fill(Color(nsColor: .textBackgroundColor))
                .overlay {
                    UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34, style: .continuous)
                        .stroke(.separator, lineWidth: 1)
                }
                // Taller than shown, so the outline stops at the sides instead of closing below.
                .frame(height: 58)
                .frame(height: 54, alignment: .top)
                .clipped()
            Capsule()
                .fill(.black)
                .frame(width: 108, height: 32)
            HStack(spacing: 0) {
                Text(shown.time)
                    .font(.system(size: 17, weight: .semibold))
                    .monospacedDigit()
                    .frame(width: 120)
                Spacer()
                StatusBarIcons(content: shown)
                    .frame(width: 120)
            }
            .foregroundStyle(.primary)
            .opacity(content == nil ? 0.35 : 1)
        }
        .frame(width: 400, height: 54)
        .overlay(alignment: .bottom) {
            if content == nil {
                Text("Device’s own status bar")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .offset(y: 26)
            }
        }
        .padding(.bottom, content == nil ? 20 : 0)
        .animation(.snappy, value: content)
        .accessibilityElement()
        .accessibilityLabel("Status bar preview")
    }
}
