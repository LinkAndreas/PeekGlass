import SwiftUI
import PeekGlassDomain

/// A small square of the background picture, or a picture symbol when there is none to show.
struct PictureThumbnail: View {
    let url: URL?

    var body: some View {
        ZStack {
            if let url, BackgroundImages.image(at: url) != nil {
                BackgroundFill(background: .image(url))
            } else {
                Color(nsColor: .quaternaryLabelColor)
                Image(systemName: "photo")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: 40, height: 40)
        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        .accessibilityHidden(true)
    }
}
