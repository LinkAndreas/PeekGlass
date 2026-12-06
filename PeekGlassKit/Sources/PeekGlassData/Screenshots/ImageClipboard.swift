import AppKit
import PeekGlassDomain

/// Puts an image on the clipboard.
@MainActor
public protocol ImageClipboard {
    func copy(_ image: CGImage)
}

public struct PasteboardImageClipboard: ImageClipboard {
    public init() {}

    public func copy(_ image: CGImage) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([NSImage(cgImage: image, size: .zero)])
    }
}
