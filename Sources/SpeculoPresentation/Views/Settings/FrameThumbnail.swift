import SwiftUI
import SpeculoDomain

/// A small phone in `style`: a bezel around a screen, or the bare screen for no frame.
struct FrameThumbnail: View {
    let style: FrameStyle

    private let size = CGSize(width: 46, height: 92)
    private let bezel: CGFloat = 4

    var body: some View {
        ZStack {
            if let color = style.color {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(color.color)
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(.primary.opacity(0.15), lineWidth: 0.5)
                    }
            }
            RoundedRectangle(cornerRadius: style.color == nil ? 12 : 9, style: .continuous)
                .fill(LinearGradient(colors: [Brand.amberLight, Brand.amber, Brand.rose],
                                     startPoint: .top, endPoint: .bottom))
                .padding(style.color == nil ? 0 : bezel)
            Capsule()
                .fill(.black)
                .frame(width: 14, height: 4)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, bezel + 4)
        }
        .frame(width: size.width, height: size.height)
        .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
    }
}
