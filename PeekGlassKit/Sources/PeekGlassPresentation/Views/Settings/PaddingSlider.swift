import SwiftUI
import PeekGlassDomain

/// Space around the device, with its value shown live and small and large squares at the ends
/// that say what less and more mean.
struct PaddingSlider: View {
    @Binding var padding: Double
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(L10n.Settings.padding)
                Spacer()
                Text(padding, format: .percent.precision(.fractionLength(0)))
                    .monospacedDigit()
                    .fontWeight(.semibold)
                    .foregroundStyle(isEnabled ? Color.accentColor : .secondary)
                    .contentTransition(.numericText(value: padding))
                    .animation(.snappy(duration: 0.15), value: padding)
            }
            HStack(spacing: 10) {
                Image(systemName: "square")
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                Slider(value: $padding, in: CaptureStyle.paddingRange)
                    .labelsHidden()
                    .accessibilityLabel(L10n.Settings.padding)
                    .accessibilityValue(padding.formatted(.percent.precision(.fractionLength(0))))
                Image(systemName: "square.dashed.inset.filled")
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
        }
    }
}
