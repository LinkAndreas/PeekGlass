import SwiftUI
import PeekGlassDomain

/// The device in its frame on the full-screen background, as the Appearance tab sets them.
struct AppearancePreview: View {
    let background: CaptureBackground
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?

    private let device = CGSize(width: 96, height: 198)

    var body: some View {
        ZStack {
            FullScreenBackground(background: background)
            FrameThumbnail(color: frameColor, size: device)
                .shadow(color: .black.opacity(0.35), radius: 10, y: 5)
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
        .animation(.snappy, value: background)
        .animation(.snappy, value: frameColor)
        .accessibilityElement()
        .accessibilityLabel(L10n.Settings.preview)
    }
}
