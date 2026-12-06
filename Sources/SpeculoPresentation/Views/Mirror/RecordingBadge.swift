import SwiftUI
import SpeculoDomain

/// Elapsed time while recording, with a softly pulsing dot.
struct RecordingBadge: View {
    let start: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.periodic(from: start, by: 1)) { context in
            let seconds = Int(context.date.timeIntervalSince(start))
            HStack(spacing: 6) {
                Circle()
                    .fill(.red)
                    .frame(width: 7, height: 7)
                    .opacity(reduceMotion || seconds.isMultiple(of: 2) ? 1 : 0.45)
                    .animation(.easeInOut(duration: 0.8), value: seconds)
                Text(String(format: "%d:%02d", seconds / 60, seconds % 60))
                    .monospacedDigit()
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.black.opacity(0.6), in: Capsule())
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Recording, \(seconds / 60) minutes \(seconds % 60) seconds")
        }
        .allowsHitTesting(false)
    }
}
