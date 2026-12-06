import SwiftUI
import ShowGlassDomain

/// The chosen background's name in small type under the swatches; a picture gets its Choose…
/// button.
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
                Text(SolidPreset(rgba)?.title ?? "Custom Color").font(.caption).foregroundStyle(.secondary)
            case .image(let url):
                Button("Choose…") {
                    if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
                }
                .controlSize(.small)
                Text(BackgroundImages.image(at: url) == nil ? "\(url.lastPathComponent) is missing" : url.lastPathComponent)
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
