import SwiftUI
import SpeculoDomain

/// Everything the Appearance tab sets, in one picture: the device upright and turned sideways,
/// in its frame, on the full-screen background, with the camera on the chosen side.
struct AppearancePreview: View {
    let background: CaptureBackground
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?
    let cameraOnRight: Bool

    private let device = CGSize(width: 64, height: 132)

    var body: some View {
        ZStack {
            FullScreenBackground(background: background)
            HStack(spacing: 36) {
                FrameThumbnail(color: frameColor, size: device)
                    .shadow(color: .black.opacity(0.3), radius: 5, y: 2)
                FrameThumbnail(color: frameColor, size: device)
                    .rotationEffect(.degrees(cameraOnRight ? 90 : -90))
                    .frame(width: device.height, height: device.width)
                    .shadow(color: .black.opacity(0.3), radius: 5, y: 2)
            }
        }
        .frame(width: 400, height: 190)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(.separator, lineWidth: 0.5)
        }
        .animation(.snappy, value: background)
        .animation(.snappy, value: frameColor)
        .animation(.spring(duration: 0.45, bounce: 0.25), value: cameraOnRight)
        .accessibilityElement()
        .accessibilityLabel("Preview")
    }
}
