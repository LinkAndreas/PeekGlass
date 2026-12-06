import CoreVideo
import Foundation

/// The latest picture from a device, and the feed for an active recording.
protocol FrameStream: AnyObject, Sendable {
    var latestFrame: CVPixelBuffer? { get }
    var latestFrameDate: Date { get }
    /// Called on the capture queue when the picture's size changes: the device rotated or unfolded.
    var onSizeChange: (@Sendable (CGSize) -> Void)? { get set }
    func reset()
    func beginRecording(_ job: RecordingJob)
    /// Finishes the recording after any frame in flight; `completion` gets the file, or nil.
    func endRecording(_ completion: @escaping @Sendable (URL?) -> Void)
}
