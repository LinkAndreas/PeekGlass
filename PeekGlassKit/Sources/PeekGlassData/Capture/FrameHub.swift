import AVFoundation
import PeekGlassDomain

/// Receives video and audio on the frame queue: keeps the latest frame for screenshots
/// and feeds an active recording.
final class FrameHub: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate,
                      AVCaptureAudioDataOutputSampleBufferDelegate, @unchecked Sendable {
    private let queue: DispatchQueue
    private let lock = NSLock()
    private var frame: CVPixelBuffer?
    private var frameDate = Date.distantPast
    private var size = CGSize.zero
    private var job: RecordingJob?
    private var sizeHandler: (@Sendable (CGSize) -> Void)?

    /// Set from the main actor, called on the frame queue.
    var onSizeChange: (@Sendable (CGSize) -> Void)? {
        get { lock.withLock { sizeHandler } }
        set { lock.withLock { sizeHandler = newValue } }
    }

    init(queue: DispatchQueue) {
        self.queue = queue
    }

    var latestFrame: CVPixelBuffer? { lock.withLock { frame } }
    var latestFrameDate: Date { lock.withLock { frameDate } }

    func reset() {
        lock.withLock {
            frame = nil
            frameDate = .distantPast
            size = .zero
        }
    }

    /// Starts with the frame already on screen, so a still screen (a sleeping or unchanging
    /// device sends no new frames) is recorded too.
    func beginRecording(_ job: RecordingJob) {
        let frame = lock.withLock {
            self.job = job
            return self.frame
        }
        guard let frame else { return }
        queue.async { job.appendVideo(frame, at: Self.now) }
    }

    func endRecording(_ completion: @escaping @Sendable (URL?) -> Void) {
        let job: RecordingJob? = lock.withLock {
            defer { self.job = nil }
            return self.job
        }
        guard let job else {
            completion(nil)
            return
        }
        // Queued behind any frame being processed, so nothing is appended after finishing.
        // The frame on screen is written once more at the moment of stopping, so a still
        // ending lasts until Stop rather than ending at the last change.
        let frame = latestFrame
        let stoppedAt = Self.now
        queue.async {
            if let frame { job.appendVideo(frame, at: stoppedAt) }
            job.finish(completion)
        }
    }

    /// The capture clock: sample buffers are stamped with host time.
    private static var now: CMTime { CMClockGetTime(CMClockGetHostTimeClock()) }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        if output is AVCaptureAudioDataOutput {
            lock.withLock { job }?.appendAudio(sampleBuffer)
            return
        }
        guard let buffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        receive(buffer, at: CMSampleBufferGetPresentationTimeStamp(sampleBuffer))
    }

    /// A new picture, from the capture session or from demo mode. Called on the frame queue.
    func receive(_ buffer: CVPixelBuffer, at time: CMTime) {
        let newSize = CGSize(width: CVPixelBufferGetWidth(buffer), height: CVPixelBufferGetHeight(buffer))
        let (changed, job, handler): (Bool, RecordingJob?, (@Sendable (CGSize) -> Void)?) = lock.withLock {
            frame = buffer
            frameDate = Date()
            defer { size = newSize }
            return (newSize != size, self.job, sizeHandler)
        }
        if changed { handler?(newSize) }
        job?.appendVideo(buffer, at: time)
    }

    /// Host time, the clock recordings are stamped with.
    static var hostTime: CMTime { now }
}
