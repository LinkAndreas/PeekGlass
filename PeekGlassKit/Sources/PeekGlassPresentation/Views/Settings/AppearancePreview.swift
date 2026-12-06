import SwiftUI
import PeekGlassDomain

/// The device in its frame on the full-screen background, as the Appearance tab sets them.
struct AppearancePreview: View {
    let background: CaptureBackground
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?

    private let device = CGSize(width: 64, height: 132)

    var body: some View {
        ZStack {
            FullScreenBackground(background: background)
            FrameThumbnail(color: frameColor, size: device)
                .shadow(color: .black.opacity(0.3), radius: 5, y: 2)
        }
        .frame(width: 400, height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
        .animation(.snappy, value: background)
        .animation(.snappy, value: frameColor)
        .accessibilityElement()
        .accessibilityLabel(L10n.Settings.preview)
    }
}
