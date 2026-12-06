import SwiftUI
import PeekGlassDomain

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
                Text(SolidPreset(rgba)?.title ?? L10n.Background.customColor).font(.caption).foregroundStyle(.secondary)
            case .image(let url):
                Button(L10n.Background.choose) {
                    if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
                }
                .controlSize(.small)
                Text(BackgroundImages.image(at: url) == nil ? L10n.Background.missing(url.lastPathComponent) : url.lastPathComponent)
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
