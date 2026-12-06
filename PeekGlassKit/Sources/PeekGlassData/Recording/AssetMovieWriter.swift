import AVFoundation
import CoreImage
import PeekGlassDomain

enum MovieWriterError: LocalizedError {
    case setup
    var errorDescription: String? { String(localized: "error.recording.setup", defaultValue: "The recording couldn’t be set up.",
                                           comment: "Shown when the movie file could not be prepared") }
}

/// HEVC (optionally with alpha) + AAC writer fed in real time from the capture queue.
/// All calls must come from the same serial queue.
final class AssetMovieWriter: MovieWriting, @unchecked Sendable {
    let url: URL
    private let writer: AVAssetWriter
    private let videoInput: AVAssetWriterInput
    private let adaptor: AVAssetWriterInputPixelBufferAdaptor
    private let audioInput: AVAssetWriterInput?
    private var startTime: CMTime?
    private var lastTime = CMTime.zero
    private var lastVideoTime = CMTime.negativeInfinity
    private var failedToStart = false

    init(url: URL, size: CGSize, alpha: Bool, audio: Bool) throws {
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
        guard writer.canAdd(videoInput) else { throw MovieWriterError.setup }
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
            guard !failedToStart else { return }
            guard writer.startWriting() else {
                failedToStart = true
                return
            }
            writer.startSession(atSourceTime: time)
            startTime = time
        }
        // Frames must move forward in time; a repeated still frame can arrive out of order.
        guard time > lastVideoTime else { return }
        guard writer.status == .writing, videoInput.isReadyForMoreMediaData,
              let pool = adaptor.pixelBufferPool else { return }

        var buffer: CVPixelBuffer?
        guard CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer) == kCVReturnSuccess, let buffer else { return }
        render(buffer)
        if adaptor.append(buffer, withPresentationTime: time) {
            lastVideoTime = time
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
        let url = url
        // No frame ever arrived (never started) or the writer already failed: leave no
        // unplayable file behind.
        guard startTime != nil, writer.status == .writing else {
            if writer.status == .writing { writer.cancelWriting() }
            try? FileManager.default.removeItem(at: url)
            completion(nil)
            return
        }
        videoInput.markAsFinished()
        audioInput?.markAsFinished()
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

/// Makes HEVC movie writers.
public struct AssetMovieWriterFactory: MovieWriterMaking {
    public init() {}

    public func makeWriter(url: URL, size: CGSize, alpha: Bool, audio: Bool) throws -> MovieWriting {
        try AssetMovieWriter(url: url, size: size, alpha: alpha, audio: audio)
    }
}
