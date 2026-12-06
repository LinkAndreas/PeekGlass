import CoreImage
import CoreVideo
import Foundation

/// Turns the current picture into a screenshot that looks exactly like the window,
/// saves it and puts it on the clipboard. Rendering and encoding happen off the main thread,
/// so the window never stalls on ⌘S.
final class ScreenshotService: @unchecked Sendable {
    private let queue = DispatchQueue(label: "Speculo.screenshot", qos: .userInitiated)
    /// Used only on `queue`.
    private let renderer = FrameRenderer()
    private let exporter: ImageExporting
    private let clipboard: ImageClipboard

    init(exporter: ImageExporting, clipboard: ImageClipboard) {
        self.exporter = exporter
        self.clipboard = clipboard
    }

    /// Copies the screenshot, and saves it to `url` if one is given.
    func capture(_ frame: CVPixelBuffer, prefs: Preferences, saveTo url: URL?,
                 completion: @escaping @MainActor (Result<Void, Error>) -> Void) {
        let renderer = renderer, exporter = exporter, clipboard = clipboard
        queue.async {
            let result: Result<CGImage, Error> = Result {
                guard let image = renderer.screenshot(of: frame, prefs: prefs) else { throw ScreenshotError.renderingFailed }
                if let url { try exporter.write(image, to: url) }
                return image
            }
            Task { @MainActor in
                if case .success(let image) = result { clipboard.copy(image) }
                completion(result.map { _ in () })
            }
        }
    }
}

enum ScreenshotError: LocalizedError {
    case renderingFailed
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .renderingFailed: "The screenshot could not be rendered."
        case .encodingFailed: "The screenshot could not be encoded as PNG."
        }
    }
}
