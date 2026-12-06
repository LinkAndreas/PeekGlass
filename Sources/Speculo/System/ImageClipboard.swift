import AppKit

/// Puts an image on the clipboard.
@MainActor
protocol ImageClipboard {
    func copy(_ image: CGImage)
}

struct PasteboardImageClipboard: ImageClipboard {
    func copy(_ image: CGImage) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([NSImage(cgImage: image, size: .zero)])
    }
}
