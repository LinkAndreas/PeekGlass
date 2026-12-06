import AppKit
import PeekGlassDomain

/// Writes an image file. Called off the main thread.
public protocol ImageExporting: Sendable {
    func write(_ image: CGImage, to url: URL) throws
}

public struct PNGImageExporter: ImageExporting {
    public init() {}

    public func write(_ image: CGImage, to url: URL) throws {
        guard let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
            throw ScreenshotError.encodingFailed
        }
        try png.write(to: url)
    }
}
