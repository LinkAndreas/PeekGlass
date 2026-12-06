import CoreImage
import CoreVideo
import Foundation
import PeekGlassDomain

/// Turns the latest picture into a screenshot that looks exactly like the window, saves it and
/// puts it on the clipboard. Rendering and encoding happen off the main thread, so the window
/// never stalls on ⌘S.
public final class FrameScreenshotter: Screenshotting, @unchecked Sendable {
    private let frames: FrameHub
    private let exporter: ImageExporting
    private let clipboard: ImageClipboard
    private let queue = DispatchQueue(label: "PeekGlass.screenshot", qos: .userInitiated)
    /// Used only on `queue`.
    private let renderer = FrameRenderer()

    /// Screenshots the pictures `capture` receives.
    public convenience init(capture: AVDeviceCapture, exporter: ImageExporting, clipboard: ImageClipboard) {
        self.init(frames: capture.frames, exporter: exporter, clipboard: clipboard)
    }

    /// Screenshots demo mode's pictures.
    public convenience init(capture: DemoDeviceCapture, exporter: ImageExporting, clipboard: ImageClipboard) {
        self.init(frames: capture.frames, exporter: exporter, clipboard: clipboard)
    }

    init(frames: FrameHub, exporter: ImageExporting, clipboard: ImageClipboard) {
        self.frames = frames
        self.exporter = exporter
        self.clipboard = clipboard
    }

    public func capture(preferences: Preferences, saveTo url: URL?,
                 completion: @escaping @MainActor (Result<Void, Error>) -> Void) -> Bool {
        guard let frame = frames.latestFrame else { return false }
        let renderer = renderer, exporter = exporter, clipboard = clipboard
        queue.async {
            let result: Result<CGImage, Error> = Result {
                guard let image = renderer.screenshot(of: frame, prefs: preferences) else {
                    throw ScreenshotError.renderingFailed
                }
                if let url { try exporter.write(image, to: url) }
                return image
            }
            Task { @MainActor in
                if case .success(let image) = result, url == nil || preferences.copyScreenshotWhenSaving {
                    clipboard.copy(image)
                }
                completion(result.map { _ in () })
            }
        }
        return true
    }
}

enum ScreenshotError: LocalizedError {
    case renderingFailed
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .renderingFailed: String(localized: "error.screenshot.rendering", defaultValue: "The screenshot couldn’t be created.",
                                      comment: "Shown when drawing the screenshot failed")
        case .encodingFailed: String(localized: "error.screenshot.encoding", defaultValue: "The screenshot couldn’t be saved as a PNG file.",
                                     comment: "Shown when the PNG could not be written")
        }
    }
}
