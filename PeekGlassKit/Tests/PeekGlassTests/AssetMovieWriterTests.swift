import AVFoundation
import CoreVideo
import Foundation
import Testing
@testable import PeekGlassData

/// The real HEVC writer turns appended frames into a playable movie, and leaves nothing behind
/// when no frame arrived.
struct AssetMovieWriterTests {
    private func temporaryMovie() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("PeekGlassTest-\(UUID().uuidString).mov")
    }

    private func finish(_ writer: AssetMovieWriter) async -> URL? {
        await withCheckedContinuation { continuation in
            writer.finish { continuation.resume(returning: $0) }
        }
    }

    @Test(arguments: [false, true])
    func writesPlayableMovie(alpha: Bool) async throws {
        let url = temporaryMovie()
        defer { try? FileManager.default.removeItem(at: url) }
        let size = CGSize(width: 320, height: 640)
        let writer = try AssetMovieWriter(url: url, size: size, alpha: alpha, audio: true)

        let start = CMClockGetTime(CMClockGetHostTimeClock())
        var rendered = 0
        for frame in 0..<30 {
            let time = CMTimeAdd(start, CMTime(value: CMTimeValue(frame), timescale: 30))
            writer.appendVideo(at: time) { buffer in
                #expect(CVPixelBufferGetWidth(buffer) == 320)
                #expect(CVPixelBufferGetHeight(buffer) == 640)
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
    }

    @Test func leavesNoFileWithoutFrames() async throws {
        let url = temporaryMovie()
        let writer = try AssetMovieWriter(url: url, size: CGSize(width: 320, height: 640), alpha: false, audio: true)
        #expect(await finish(writer) == nil)
        #expect(!FileManager.default.fileExists(atPath: url.path))
    }
}
