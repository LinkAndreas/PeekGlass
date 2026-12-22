import AVFoundation
import CoreImage
import PeekGlassDomain

enum MovieWriterError: LocalizedError {
    case setup
    var errorDescription: String? { String(localized: "error.recording.setup", defaultValue: "The recording couldn’t be set up.",
                                           comment: "Shown when the movie file could not be prepared") }
}

/// HEVC (optionally with alpha) or H.264 with AAC, in MP4 or a QuickTime movie, fed in real
/// time from the capture queue.
/// All calls must come from the same serial queue. Frames and sound are appended only when the
/// writer is ready for them, so a slow encoder drops samples instead of falling behind.
final class AssetMovieWriter: MovieWriting, @unchecked Sendable {
    let url: URL
    private let writer: AVAssetWriter
    private let video: AVAssetWriterInput.PixelBufferReceiver
    private let audio: AVAssetWriterInput.SampleBufferReceiver?
    private var startTime: CMTime?
    private var lastTime = CMTime.zero
    private var lastVideoTime = CMTime.negativeInfinity
    private var failedToStart = false

    init(url: URL, size: CGSize, format: RecordingFormat, alpha: Bool, audio: Bool) throws {
        let writer = try AVAssetWriter(outputURL: url, fileType: format == .mov ? .mov : .mp4)
        let width = Int(size.width), height = Int(size.height)
        // MP4 can't hold transparency.
        let alpha = alpha && format.keepsTransparency
        let codec: AVVideoCodecType = switch format {
        case .mp4H264: .h264
        case .mp4, .mov: alpha ? .hevcWithAlpha : .hevc
        }

        var videoSettings: [String: Any] = [
            AVVideoCodecKey: codec,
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
        guard writer.canAdd(videoInput) else { throw MovieWriterError.setup }
        // IOSurface-backed BGRA buffers, which Core Image renders into directly.
        let attributes = CVPixelBufferCreationAttributes(CVPixelBufferAttributes(rawAttributes: [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferIOSurfacePropertiesKey as String: [String: String]()
        ]))
        video = writer.inputPixelBufferReceiver(for: videoInput, pixelBufferAttributes: attributes)

        var audioReceiver: AVAssetWriterInput.SampleBufferReceiver?
        if audio {
            let input = AVAssetWriterInput(mediaType: .audio, outputSettings: [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVNumberOfChannelsKey: 2,
                AVSampleRateKey: 48_000,
                AVEncoderBitRateKey: 192_000
            ])
            if writer.canAdd(input) { audioReceiver = writer.inputReceiver(for: input) }
        }

        self.url = url
        self.writer = writer
        self.audio = audioReceiver
    }

    /// Starts the file on the first frame, then asks `render` to fill a pooled buffer.
    func appendVideo(at time: CMTime, render: (CVPixelBuffer) -> Void) {
        if startTime == nil {
            guard !failedToStart else { return }
            do {
                try writer.start()
            } catch {
                failedToStart = true
                return
            }
            writer.startSession(atSourceTime: time)
            startTime = time
        }
        // Frames must move forward in time; a repeated still frame can arrive out of order.
        guard time > lastVideoTime, writer.status == .writing, let pool = video.pixelBufferPool,
              let buffer = try? pool.makeMutablePixelBuffer() else { return }
        buffer.withUnsafeBuffer { render($0) }
        if (try? video.appendImmediately(CVReadOnlyPixelBuffer(buffer), with: time)) == true {
            lastVideoTime = time
            lastTime = CMTimeMaximum(lastTime, time)
        }
    }

    func appendAudio(_ sample: CMSampleBuffer) {
        guard let startTime, let audio, writer.status == .writing else { return }
        let time = CMSampleBufferGetPresentationTimeStamp(sample)
        let duration = CMSampleBufferGetDuration(sample)
        guard time >= startTime else { return }
        if (try? audio.appendImmediately(CMReadySampleBuffer(unsafeBuffer: sample))) == true {
            lastTime = CMTimeMaximum(lastTime, time + duration)
        }
    }

    func finish(_ completion: @escaping @Sendable (URL?) -> Void) {
        let url = url
        // No frame ever arrived (never started) or the writer already failed: leave no
        // unplayable file behind.
        guard startTime != nil, writer.status == .writing else {
            if writer.status == .writing { writer.cancelWriting() }
            try? FileManager.default.removeItem(at: url)
            completion(nil)
            return
        }
        video.finish()
        audio?.finish()
        writer.endSession(atSourceTime: lastTime)
        writer.finishWriting { [writer] in
            if writer.status == .completed {
                completion(url)
            } else {
                try? FileManager.default.removeItem(at: url)
                completion(nil)
            }
        }
    }
}

/// Makes movie writers.
public struct AssetMovieWriterFactory: MovieWriterMaking {
    public init() {}

    public func makeWriter(url: URL, size: CGSize, format: RecordingFormat, alpha: Bool, audio: Bool) throws -> MovieWriting {
        try AssetMovieWriter(url: url, size: size, format: format, alpha: alpha, audio: audio)
    }
}
