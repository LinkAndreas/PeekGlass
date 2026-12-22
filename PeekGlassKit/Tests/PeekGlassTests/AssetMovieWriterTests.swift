import AVFoundation
import CoreVideo
import Foundation
import Testing
import PeekGlassDomain
@testable import PeekGlassData

/// The real writer turns appended frames into a playable movie in each format, and leaves
/// nothing behind when no frame arrived.
struct AssetMovieWriterTests {
    private func temporaryMovie(_ format: RecordingFormat = .mov) -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent("PeekGlassTest-\(UUID().uuidString).\(format.fileExtension)")
    }

    private func finish(_ writer: AssetMovieWriter) async -> URL? {
        await withCheckedContinuation { continuation in
            writer.finish { continuation.resume(returning: $0) }
        }
    }

    @Test(arguments: RecordingFormat.allCases, [false, true])
    func writesPlayableMovie(format: RecordingFormat, alpha: Bool) async throws {
        try await writeMovie(format: format, alpha: alpha, size: CGSize(width: 320, height: 640))
    }

    /// The largest canvas a recording gets, upright; H.264 has the tightest size limits.
    @Test(arguments: RecordingFormat.allCases)
    func writesLargestCanvas(format: RecordingFormat) async throws {
        try await writeMovie(format: format, alpha: false, size: CGSize(width: 2160, height: 3840))
    }

    private func writeMovie(format: RecordingFormat, alpha: Bool, size: CGSize) async throws {
        let url = temporaryMovie(format)
        defer { try? FileManager.default.removeItem(at: url) }
        let writer = try AssetMovieWriter(url: url, size: size, format: format, alpha: alpha, audio: true)

        let start = CMClockGetTime(CMClockGetHostTimeClock())
        var rendered = 0
        for frame in 0..<30 {
            let time = CMTimeAdd(start, CMTime(value: CMTimeValue(frame), timescale: 30))
            writer.appendVideo(at: time) { buffer in
                #expect(CVPixelBufferGetWidth(buffer) == Int(size.width))
                #expect(CVPixelBufferGetHeight(buffer) == Int(size.height))
                rendered += 1
            }
            // A real-time writer drops frames it isn't ready for; give the encoder a moment.
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(rendered > 0)

        let saved = try #require(await finish(writer))
        let asset = AVURLAsset(url: saved)
        let tracks = try await asset.loadTracks(withMediaType: .video)
        let track = try #require(tracks.first)
        let naturalSize = try await track.load(.naturalSize)
        #expect(naturalSize == size)
        #expect(try await asset.load(.duration).seconds > 0)
        // Only MOV can hold transparency; MP4 recordings are opaque.
        let characteristics = try await track.load(.mediaCharacteristics)
        #expect(characteristics.contains(.containsAlphaChannel) == (alpha && format == .mov))
    }

    @Test func leavesNoFileWithoutFrames() async throws {
        let url = temporaryMovie()
        let writer = try AssetMovieWriter(url: url, size: CGSize(width: 320, height: 640), format: .mov, alpha: false, audio: true)
        #expect(await finish(writer) == nil)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }
}
