import SwiftUI
import ShowGlassDomain

/// The rose Mac window of the brand mark, with its three window dots.
struct BrandWindowShape: View {
    let size: CGSize
    let scale: CGFloat

    var body: some View {
        RoundedRectangle(cornerRadius: 100 * scale, style: .continuous)
            .fill(Brand.windowGradient)
            .overlay(alignment: .topLeading) {
                HStack(spacing: 20 * scale) {
                    ForEach(0..<3, id: \.self) { _ in
                        Circle().fill(Brand.windowDot).frame(width: 44 * scale, height: 44 * scale)
                    }
                }
                .padding(.leading, 52 * scale)
                .padding(.top, 50 * scale)
            }
            .frame(width: size.width, height: size.height)
            .shadow(color: Brand.burgundy.opacity(0.25), radius: 20 * scale, y: 10 * scale)
    }
}
