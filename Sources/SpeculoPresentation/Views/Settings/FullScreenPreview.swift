import SwiftUI
import SpeculoDomain

/// A small Mac display showing the device in full screen: the chosen background around it and
/// the device in its current frame, centered.
struct FullScreenPreview: View {
    let background: CaptureBackground
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?

    private let screen = CGSize(width: 256, height: 160)

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                FullScreenBackground(background: background)
                FrameThumbnail(color: frameColor,
                               size: CGSize(width: screen.height * 0.86 * 0.48, height: screen.height * 0.86))
                    .shadow(color: .black.opacity(0.3), radius: 4, y: 1)
            }
            .frame(width: screen.width, height: screen.height)
            .clipShape(RoundedRectangle(cornerRadius: 3, style: .continuous))
            .padding(6)
            .background(.black, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .strokeBorder(.primary.opacity(0.2), lineWidth: 0.5)
            }
            // The stand.
            UnevenRoundedRectangle(bottomLeadingRadius: 3, bottomTrailingRadius: 3)
                .fill(.quaternary)
                .frame(width: 56, height: 18)
            Capsule()
                .fill(.quaternary)
                .frame(width: 96, height: 4)
        }
        .animation(.snappy, value: background)
        .animation(.snappy, value: frameColor)
        .accessibilityElement()
        .accessibilityLabel("Full-screen preview")
    }
}
