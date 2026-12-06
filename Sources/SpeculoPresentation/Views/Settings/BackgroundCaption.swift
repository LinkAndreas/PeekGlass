import SwiftUI
import SpeculoDomain

/// A line, inside the picker's row, naming the chosen background; a color gets its color well and a picture its
/// Choose… button.
struct BackgroundCaption: View {
    var title = "Background"
    @Binding var background: CaptureBackground
    let none: BackgroundNone

    var body: some View {
        HStack(spacing: 8) {
            Text(title)
            Spacer()
            HStack(spacing: 8) {
            switch background {
            case .none:
                Text(none.title).foregroundStyle(.secondary)
            case .gradient(let preset):
                Text(preset.title).foregroundStyle(.secondary)
            case .color(let rgba):
                Text("Color").foregroundStyle(.secondary)
                ColorPicker("Background color", selection: Binding(
                    get: { rgba.color },
                    set: { background = .color(RGBA($0)) }
                ), supportsOpacity: false)
                .labelsHidden()
            case .image(let url):
                Text(url.lastPathComponent)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .foregroundStyle(.secondary)
                Button("Choose…") {
                    if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
                }
                .controlSize(.small)
            }
        }
    }
}
}
