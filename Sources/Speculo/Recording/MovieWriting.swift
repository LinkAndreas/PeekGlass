import CoreMedia
import CoreVideo
import Foundation

/// Writes a movie from frames and sound fed in real time. All calls come from one serial queue.
protocol MovieWriting: AnyObject, Sendable {
    /// Asks `render` to fill a buffer for the frame at `time`.
    func appendVideo(at time: CMTime, render: (CVPixelBuffer) -> Void)
    func appendAudio(_ sample: CMSampleBuffer)
    /// `completion` gets the finished file, or nil if nothing could be written.
    func finish(_ completion: @escaping @Sendable (URL?) -> Void)
}

/// Creates a movie writer for a new recording.
protocol MovieWriterMaking {
    func makeWriter(url: URL, size: CGSize, alpha: Bool, audio: Bool) throws -> MovieWriting
}
