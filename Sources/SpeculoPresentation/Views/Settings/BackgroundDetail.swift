import SwiftUI
import SpeculoDomain

/// The extra control a background needs: the color well for a color, the file for a picture.
struct BackgroundDetail: View {
    @Binding var background: CaptureBackground

    var body: some View {
        switch background {
        case .color(let rgba):
            ColorPicker("Color", selection: Binding(
                get: { rgba.color },
                set: { background = .color(RGBA($0)) }
            ), supportsOpacity: false)
        case .image(let url):
            LabeledContent("Picture") {
                HStack(spacing: 8) {
                    Text(url.lastPathComponent)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.secondary)
                    Button("Choose…") {
                        if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
                    }
                }
            }
        case .none, .gradient:
            EmptyView()
        }
    }
}
