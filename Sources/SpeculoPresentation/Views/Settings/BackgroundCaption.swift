import SwiftUI
import SpeculoDomain

/// The chosen background's name in small type under the swatches; a color gets its color well
/// and a picture its Choose… button.
struct BackgroundCaption: View {
    @Binding var background: CaptureBackground
    /// A background under the pointer, named instead of the chosen one.
    let hovered: CaptureBackground?
    let none: BackgroundNone

    var body: some View {
        HStack(spacing: 6) {
            switch hovered ?? background {
            case .none:
                Text(none.title).font(.caption).foregroundStyle(.secondary)
            case .gradient(let preset):
                Text(preset.title).font(.caption).foregroundStyle(.secondary)
            case .color(let rgba):
                ColorPicker("Background color", selection: Binding(
                    get: { rgba.color },
                    set: { background = .color(RGBA($0)) }
                ), supportsOpacity: false)
                .labelsHidden()
                .controlSize(.small)
                Text("Color").font(.caption).foregroundStyle(.secondary)
            case .image(let url):
                Button("Choose…") {
                    if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
                }
                .controlSize(.small)
                Text(url.lastPathComponent)
                    .font(.caption)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .frame(maxWidth: 160, alignment: .trailing)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(minHeight: 18)
        .padding(.trailing, 3)
    }
}
