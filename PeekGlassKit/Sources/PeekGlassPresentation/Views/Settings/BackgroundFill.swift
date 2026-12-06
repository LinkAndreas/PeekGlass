import AppKit
import SwiftUI
import PeekGlassDomain

/// Fills its space with a capture background; transparency shows as a checkerboard.
struct BackgroundFill: View {
    let background: CaptureBackground

    var body: some View {
        switch background {
        case .none:
            Checkerboard()
        case .gradient(let preset):
            LinearGradient(colors: preset.colors.map(\.color), startPoint: .topLeading, endPoint: .bottomTrailing)
        case .color(let rgba):
            rgba.color
        case .image(let url):
            if let image = BackgroundImages.image(at: url) {
                // Fills whatever space it's given, cropping the picture rather than growing.
                Color.clear
                    .overlay {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFill()
                    }
                    .clipped()
            } else {
                Checkerboard()
            }
        }
    }
}
