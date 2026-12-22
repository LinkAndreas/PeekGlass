import Foundation
import PeekGlassDomain

/// Records the captured frames, composited into the device frame, with the device's sound.
@MainActor
public final class FrameScreenRecorder: ScreenRecording {
    private let frames: FrameHub
    private let writers: MovieWriterMaking

    /// Records the pictures and sound `capture` receives.
    public convenience init(capture: AVDeviceCapture, writers: MovieWriterMaking) {
        self.init(frames: capture.frames, writers: writers)
    }

    public convenience init(capture: DemoDeviceCapture, writers: MovieWriterMaking) {
        self.init(frames: capture.frames, writers: writers)
    }

    init(frames: FrameHub, writers: MovieWriterMaking) {
        self.frames = frames
        self.writers = writers
    }

    public func start(to url: URL, pictureSize: CGSize, preferences: Preferences) throws {
        let layout = DeviceLayout(screenPixels: pictureSize, flip: preferences.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: preferences, maxLongEdge: 3840)
        // A framed recording without a background keeps the transparent corners, like the
        // window and screenshots, in a format that can hold them.
        let writer = try writers.makeWriter(url: url, size: canvas, format: preferences.recordingFormat,
                                            alpha: preferences.recordingsHaveTransparency, audio: true)
        frames.beginRecording(RecordingJob(writer: writer, prefs: preferences, canvas: canvas))
    }

    public func stop(_ completion: @escaping @MainActor (URL?) -> Void) {
        frames.endRecording { url in
            Task { @MainActor in completion(url) }
        }
    }
}
