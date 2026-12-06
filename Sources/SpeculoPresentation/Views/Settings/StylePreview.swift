import SwiftUI
import SpeculoDomain

/// A live, scaled-down picture of a capture in `style`, laid out with the same composition
/// the renderer uses.
struct StylePreview: View {
    let style: CaptureStyle
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?
    var statusBarTime: String?

    /// Roughly an iPhone, with or without its frame.
    private var device: CGSize { frameColor == nil ? CGSize(width: 46, height: 100) : CGSize(width: 50, height: 104) }

    var body: some View {
        GeometryReader { proxy in
            let composition = style.compose(content: device)
            let scale = min(proxy.size.width / composition.canvas.width,
                            proxy.size.height / composition.canvas.height)
            let canvas = CGSize(width: composition.canvas.width * scale, height: composition.canvas.height * scale)
            let rect = composition.device
            ZStack(alignment: .topLeading) {
                BackgroundFill(background: style.background)
                FrameThumbnail(color: frameColor, size: CGSize(width: rect.width * scale, height: rect.height * scale),
                               statusBarTime: statusBarTime)
                    .shadow(color: .black.opacity(style.shadow && !style.isPlain ? 0.35 : 0),
                            radius: rect.height * scale * 0.04, y: rect.height * scale * 0.012)
                    .offset(x: rect.minX * scale, y: rect.minY * scale)
            }
            .frame(width: canvas.width, height: canvas.height)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(.separator, lineWidth: 0.5)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .animation(.snappy, value: style)
        }
        .accessibilityElement()
        .accessibilityLabel("Preview")
    }
}
