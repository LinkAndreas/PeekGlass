import SwiftUI
import UniformTypeIdentifiers
import PeekGlassDomain

/// The background picture: its thumbnail and name, a Choose… button, and room to drop a
/// picture from Finder, which lights up while one is dragged over it.
struct PictureChooser: View {
    @Binding var background: CaptureBackground
    @State private var isTargeted = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 9, style: .continuous)
        HStack(spacing: 12) {
            PictureThumbnail(url: url)
            Text(name)
                .font(.subheadline)
                .foregroundStyle(isMissing ? Color.orange : .secondary)
                .lineLimit(2)
                .truncationMode(.middle)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(L10n.Background.choose) {
                if let chosen = ImagePanel.choose(from: url) { background = .image(chosen) }
            }
        }
        .padding(10)
        .background(isTargeted ? Color.accentColor.opacity(0.08) : .clear, in: shape)
        .overlay {
            shape.strokeBorder(isTargeted ? Color.accentColor : Color.primary.opacity(0.2),
                               style: StrokeStyle(lineWidth: isTargeted ? 2 : 1, dash: isTargeted ? [] : [4, 3]))
        }
        .dropDestination(for: URL.self) { urls, _ in
            guard let picture = urls.first(where: Self.isPicture) else { return false }
            BackgroundImages.forget(picture)
            background = .image(picture)
            return true
        } isTargeted: { isTargeted = $0 }
        .animation(.snappy(duration: 0.15), value: isTargeted)
    }

    private var url: URL? {
        if case .image(let url) = background { url } else { nil }
    }

    private var isMissing: Bool {
        guard let url else { return false }
        return BackgroundImages.image(at: url) == nil
    }

    private var name: String {
        guard let url else { return L10n.Background.dropPicture }
        return isMissing ? L10n.Background.missing(url.lastPathComponent) : url.lastPathComponent
    }

    private static func isPicture(_ url: URL) -> Bool {
        UTType(filenameExtension: url.pathExtension)?.conforms(to: .image) ?? false
    }
}
