import SwiftUI
import PeekGlassDomain

/// An aspect ratio drawn as its shape; Fit Device, which has no fixed shape, is dashed.
struct AspectGlyph: View {
    let aspect: CaptureAspect

    var body: some View {
        let size = Self.size(for: aspect.ratio)
        RoundedRectangle(cornerRadius: 3, style: .continuous)
            .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: aspect.ratio == nil ? [3, 2] : []))
            .frame(width: size.width, height: size.height)
            .frame(height: 24)
            .accessibilityHidden(true)
    }

    /// Fits the shape into a 26 × 24 box; Fit Device is drawn like a phone.
    private static func size(for ratio: CGFloat?) -> CGSize {
        let ratio = ratio ?? 0.6
        return ratio >= 1 ? CGSize(width: 26, height: 26 / ratio) : CGSize(width: 24 * ratio, height: 24)
    }
}
