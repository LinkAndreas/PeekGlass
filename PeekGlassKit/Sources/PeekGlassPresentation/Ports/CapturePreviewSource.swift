import QuartzCore
import PeekGlassDomain

/// Supplies the live picture for the window, without the view knowing how it's captured.
@MainActor
public protocol CapturePreviewSource: AnyObject {
    func makePreviewLayer() -> CALayer
}
