import AVFoundation
import CoreImage

enum RecorderError: LocalizedError {
    case setup
    var errorDescription: String? { "The video writer could not be configured." }
}

/// HEVC (optionally with alpha) + AAC writer fed in real time from the capture queue.
/// All calls must come from the same serial queue.
final class Recorder: @unchecked Sendable {
    let url: URL
    private let writer: AVAssetWriter
    private let videoInput: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let audioInput: AVAssetWriterInput?
    private var startTime: CMTime?
    private var lastTime = CMTime.zero

    init(url: URL, size: CGSize, alpha: Bool, audio: Bool) throws {
        try? FileManager.default.removeItem(at: url)
        let writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        let width = Int(size.width), height = Int(size.height)

        var videoSettings: [String: Any] = [
            AVVideoCodecKey: alpha ? AVVideoCodecType.hevcWithAlpha : AVVideoCodecType.hevc,
            AVVideoWidthKey: width,
            AVVideoHeightKey: height
        ]
        if !alpha {
            let bitrate = min(max(width * height * 6, 8_000_000), 40_000_000)
            videoSettings[AVVideoCompressionPropertiesKey] = [
                AVVideoAverageBitRateKey: bitrate,
                AVVideoExpectedSourceFrameRateKey: 60
            ]
        }
        let videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoInput.expectsMediaDataInRealTime = true
        guard writer.canAdd(videoInput) else { throw RecorderError.setup }
        writer.add(videoInput)

        let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: videoInput, sourcePixelBufferAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: Any]()
        ])

        var audioInput: AVAssetWriterInput?
        if audio {
            let input = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVNumberOfChannelsKey: 2,
                AVSampleRateKey: 48_000,
                AVEncoderBitRateKey: 192_000
            ])
            input.expectsMediaDataInRealTime = true
            if writer.canAdd(input) {
                writer.add(input)
                audioInput = input
            }
        }

        self.url = url
        self.writer = writer
        self.videoInput = videoInput
        self.adaptor = adaptor
        self.audioInput = audioInput
    }

    /// Starts the file on the first frame, then asks `render` to fill a pooled buffer.
    func appendVideo(at time: CMTime, render: (CVPixelBuffer) -> Void) {
        if startTime == nil {
            guard writer.startWriting() else { return }
            writer.startSession(atSourceTime: time)
            startTime = time
        }
        guard writer.status == .writing, videoInput.isReadyForMoreMediaData,
              let pool = adaptor.pixelBufferPool else { return }

        var buffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess, let buffer else { return }
        render(buffer)
        if adaptor.append(buffer, withPresentationTime: time) {
            lastTime = CMTimeMaximum(lastTime, time)
        }
    }

    func appendAudio(_ sample: CMSampleBuffer) {
        guard let startTime, let audioInput, writer.status == .writing,
              audioInput.isReadyForMoreMediaData else { return }
        let time = CMSampleBufferGetPresentationTimeStamp(sample)
        guard time >= startTime else { return }
        if audioInput.append(sample) {
            lastTime = CMTimeMaximum(lastTime, time + CMSampleBufferGetDuration(sample))
        }
    }

    func finish(_ completion: @escaping @Sendable (URL?) -> Void) {
        // No frame ever arrived (never started) or the writer already failed.
        guard startTime != nil, writer.status == .writing else {
            completion(nil)
            return
        }
        videoInput.markAsFinished()
        audioInput?.markAsFinished()
        writer.endSession(atSourceTime: lastTime)
        let url = url
        writer.finishWriting { [writer] in
            completion(writer.status == .completed ? url : nil)
        }
    }
}

/// One recording in progress: renders each captured frame into the device frame and writes it.
final class RecordingJob: @unchecked Sendable {
    let recorder: Recorder
    let prefs: Preferences
    let canvas: CGSize
    private let renderer = FrameRenderer()

    init(recorder: Recorder, prefs: Preferences, canvas: CGSize) {
        self.recorder = recorder
        self.prefs = prefs
        self.canvas = canvas
    }

    func appendVideo(_ buffer: CVPixelBuffer, at time: CMTime) {
        let screen = CIImage(cvPixelBuffer: buffer)
        let layout = DeviceLayout(screenPixels: screen.extent.size, flip: prefs.flipLandscape)
        let image = renderer.render(screen: screen, layout: layout, prefs: prefs, canvas: canvas)
        let bounds = CGRect(origin: .zero, size: canvas)
        recorder.appendVideo(at: time) { output in
            renderer.context.render(image, to: output, bounds: bounds, colorSpace: FrameRenderer.colorSpace)
        }
    }

    func appendAudio(_ sample: CMSampleBuffer) {
        recorder.appendAudio(sample)
    }
}
