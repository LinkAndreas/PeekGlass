import AppKit

/// Writes an image file. Called off the main thread.
protocol ImageExporting: Sendable {
    func write(_ image: CGImage, to url: URL) throws
}

struct PNGImageExporter: ImageExporting {
    func write(_ image: CGImage, to url: URL) throws {
        guard let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
            throw ScreenshotError.encodingFailed
        }
        try png.write(to: url)
    }
}
