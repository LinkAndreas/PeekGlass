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
            UnevenRoundedRectangle(topLeadingRadius: 34, topTrailingRadius: 34, style: .continuous)
                .fill(SampleScreen.gradient)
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
            .foregroundStyle(.white)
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
