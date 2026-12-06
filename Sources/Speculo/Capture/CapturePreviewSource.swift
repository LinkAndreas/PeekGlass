import QuartzCore

/// Supplies the live picture for the window, without the view knowing how it's captured.
@MainActor
protocol CapturePreviewSource: AnyObject {
    func makePreviewLayer() -> CALayer
}
