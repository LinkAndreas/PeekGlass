import SwiftUI
import PeekGlassDomain

/// A small phone turned sideways, its camera cutout on one side.
struct LandscapeThumbnail: View {
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?
    let cameraOnRight: Bool

    var body: some View {
        let bezel: CGFloat = frameColor == nil ? 0 : 3
        ZStack {
            if let frameColor {
                RoundedRectangle(cornerRadius: 9, style: .continuous).fill(frameColor.color)
            }
            RoundedRectangle(cornerRadius: 9 - bezel, style: .continuous)
                .fill(LinearGradient(colors: [Brand.amberLight, Brand.amber, Brand.rose],
                                     startPoint: .leading, endPoint: .trailing))
                .padding(bezel)
            Capsule()
                .fill(.black)
                .frame(width: 4, height: 12)
                .frame(maxWidth: .infinity, alignment: cameraOnRight ? .trailing : .leading)
                .padding(.horizontal, bezel + 3)
        }
        .frame(width: 70, height: 34)
        .overlay {
            RoundedRectangle(cornerRadius: 9, style: .continuous).strokeBorder(.primary.opacity(0.15), lineWidth: 0.5)
        }
        .accessibilityHidden(true)
    }
}
