import AVFoundation
import CoreImage
import PeekGlassDomain

/// One recording in progress: renders each captured frame into the device frame and writes it.
final class RecordingJob: @unchecked Sendable {
    let writer: MovieWriting
    let prefs: Preferences
    let canvas: CGSize
    private let renderer = FrameRenderer()
    /// The size frames were laid out for at the start; the device can rotate mid-recording.
    private var natural: (picture: CGSize, canvas: CGSize)?

    init(writer: MovieWriting, prefs: Preferences, canvas: CGSize) {
        self.writer = writer
        self.prefs = prefs
        self.canvas = canvas
    }

    func appendVideo(_ buffer: CVPixelBuffer, at time: CMTime) {
        let size = CGSize(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let layout = DeviceLayout(screenPixels: size, flip: prefs.flipLandscape)
        let screen = CIImage(cvPixelBuffer: buffer)
        let image = opaque(fitted(renderer.render(screen: screen, layout: layout, prefs: prefs,
                                                  canvas: naturalCanvas(for: size, layout: layout))))
        let bounds = CGRect(origin: .zero, size: canvas)
        writer.appendVideo(at: time) { output in
            renderer.context.render(image, to: output, bounds: bounds, colorSpace: FrameRenderer.colorSpace)
        }
    }

    /// The canvas this frame would have had on its own. The same as the movie's unless the
    /// device turned since recording started.
    private func naturalCanvas(for picture: CGSize, layout: DeviceLayout) -> CGSize {
        if let natural, natural.picture == picture { return natural.canvas }
        let size = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: max(canvas.width, canvas.height))
        natural = (picture, size)
        return size
    }

    /// Scales a frame rendered on its own canvas to fit the movie's, centered, instead of
    /// stretching a turned device into the shape the recording started with.
    private func fitted(_ image: CIImage) -> CIImage {
        let extent = image.extent
        guard extent.size != canvas, extent.width > 0, extent.height > 0 else { return image }
        let scale = min(canvas.width / extent.width, canvas.height / extent.height)
        let x = (canvas.width - extent.width * scale) / 2 - extent.minX * scale
        let y = (canvas.height - extent.height * scale) / 2 - extent.minY * scale
        let placed = image.transformed(by: CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: x, ty: y))
        // The rest of the movie's frame: clear when it keeps transparency, else black.
        let base = CIImage(color: CIColor(red: 0, green: 0, blue: 0, alpha: prefs.recordingsHaveTransparency ? 0 : 1))
            .cropped(to: CGRect(origin: .zero, size: canvas))
        return placed.composited(over: base)
    }

    /// Transparent corners and padding become black in a format that can't keep them, instead
    /// of whatever the encoder makes of them.
    private func opaque(_ image: CIImage) -> CIImage {
        guard prefs.capturesHaveTransparency, !prefs.recordingsHaveTransparency else { return image }
        return image.composited(over: CIImage(color: .black).cropped(to: CGRect(origin: .zero, size: canvas)))
    }

    func appendAudio(_ sample: CMSampleBuffer) {
        writer.appendAudio(sample)
    }

    func finish(_ completion: @escaping @Sendable (URL?) -> Void) {
        writer.finish(completion)
    }
}
