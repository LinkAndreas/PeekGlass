import Foundation

/// Records the captured frames, composited into the device frame, with the device's sound.
@MainActor
final class FrameScreenRecorder: ScreenRecording {
    private let frames: FrameHub
    private let writers: MovieWriterMaking

    init(frames: FrameHub, writers: MovieWriterMaking) {
        self.frames = frames
        self.writers = writers
    }

    func start(to url: URL, pictureSize: CGSize, preferences: Preferences) throws {
        let layout = DeviceLayout(screenPixels: pictureSize, flip: preferences.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: preferences, maxLongEdge: 3840)
        // A framed recording keeps the transparent corners, like the window and screenshots.
        let writer = try writers.makeWriter(url: url, size: canvas, alpha: preferences.showBezel, audio: true)
        frames.beginRecording(RecordingJob(writer: writer, prefs: preferences, canvas: canvas))
    }

    func stop(_ completion: @escaping @MainActor (URL?) -> Void) {
        frames.endRecording { url in
            Task { @MainActor in completion(url) }
        }
    }
}
