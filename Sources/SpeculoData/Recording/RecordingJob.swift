import AVFoundation
import CoreImage
import SpeculoDomain

/// One recording in progress: renders each captured frame into the device frame and writes it.
final class RecordingJob: @unchecked Sendable {
    let writer: MovieWriting
    let prefs: Preferences
    let canvas: CGSize
    private let renderer = FrameRenderer()

    init(writer: MovieWriting, prefs: Preferences, canvas: CGSize) {
        self.writer = writer
        self.prefs = prefs
        self.canvas = canvas
    }

    func appendVideo(_ buffer: CVPixelBuffer, at time: CMTime) {
        let size = CGSize(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let layout = DeviceLayout(screenPixels: size, flip: prefs.flipLandscape)
        let screen = renderer.screen(buffer, layout: layout, prefs: prefs)
        let image = renderer.render(screen: screen, layout: layout, prefs: prefs, canvas: canvas)
        let bounds = CGRect(origin: .zero, size: canvas)
        writer.appendVideo(at: time) { output in
            renderer.context.render(image, to: output, bounds: bounds, colorSpace: FrameRenderer.colorSpace)
        }
    }

    func appendAudio(_ sample: CMSampleBuffer) {
        writer.appendAudio(sample)
    }

    func finish(_ completion: @escaping @Sendable (URL?) -> Void) {
        writer.finish(completion)
    }
}
