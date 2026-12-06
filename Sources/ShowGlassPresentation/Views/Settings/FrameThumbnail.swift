import SwiftUI
import ShowGlassDomain

/// A small phone with a frame of `color`, or the bare screen when `color` is `nil`.
struct FrameThumbnail: View {
    let color: RGBA?
    var size = CGSize(width: 44, height: 88)

    var body: some View {
        let bezel = color == nil ? 0 : size.width * 0.09
        let radius = size.width * 0.27
        ZStack {
            if let color {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(color.color)
                    .overlay {
                        RoundedRectangle(cornerRadius: radius, style: .continuous)
                            .strokeBorder(.primary.opacity(0.15), lineWidth: 0.5)
                    }
            }
            RoundedRectangle(cornerRadius: radius - bezel, style: .continuous)
                .fill(SampleScreen.gradient)
                .padding(bezel)
            Capsule()
                .fill(.black)
                .frame(width: size.width * 0.3, height: size.width * 0.09)
                .frame(maxHeight: .infinity, alignment: .top)
                .padding(.top, bezel + size.width * 0.08)
        }
        .frame(width: size.width, height: size.height)
    }
}
