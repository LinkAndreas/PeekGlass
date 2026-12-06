import SwiftUI
import PeekGlassDomain

/// Elapsed time while recording: a red pill like iOS's own recording indicator, with a softly
/// pulsing dot, legible over any screen.
struct RecordingBadge: View {
    let start: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: start, by: 1)) { context in
            let seconds = Int(context.date.timeIntervalSince(start))
            HStack(spacing: 7) {
                Circle()
                    .fill(.white)
                    .frame(width: 8, height: 8)
                    .opacity(reduceMotion || seconds.isMultiple(of: 2) ? 1 : 0.4)
                    .animation(.easeInOut(duration: 0.8), value: seconds)
                Text(Self.format(seconds))
                    .monospacedDigit()
            }
            .font(.system(.callout, design: .rounded, weight: .bold))
            .foregroundStyle(.white)
            .modifier(BadgeBackground(tint: Color(red: 0.92, green: 0.2, blue: 0.2)))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(L10n.Notice.recordingDuration(
                Duration.seconds(seconds).formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))))
        }
        .allowsHitTesting(false)
    }

    /// 0:05, 12:34, 1:02:03.
    static func format(_ seconds: Int) -> String {
        seconds >= 3600
            ? String(format: "%d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60)
            : String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
