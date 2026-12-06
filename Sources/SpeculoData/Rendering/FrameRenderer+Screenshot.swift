import CoreImage
import CoreVideo
import SpeculoDomain

extension FrameRenderer {
    /// Exactly what the window shows, at full resolution: the framed device on a transparent
    /// background, or the bare screen when the frame is off.
    func screenshot(of frame: CVPixelBuffer, prefs: Preferences) -> CGImage? {
        let size = CGSize(width: CVPixelBufferGetWidth(frame), height: CVPixelBufferGetHeight(frame))
        let layout = DeviceLayout(screenPixels: size, flip: prefs.flipLandscape)
        let screen = screen(frame, layout: layout, prefs: prefs)
        let canvas = Self.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 8192)
        return cgImage(render(screen: screen, layout: layout, prefs: prefs, canvas: canvas), size: canvas)
    }
}
