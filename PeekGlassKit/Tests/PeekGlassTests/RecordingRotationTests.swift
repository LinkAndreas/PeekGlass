import CoreMedia
import CoreVideo
import Foundation
import Testing
import PeekGlassDomain
@testable import PeekGlassData

/// A device turned during a recording is fitted into the movie, not stretched to its shape.
struct RecordingRotationTests {
    /// Keeps the last rendered frame.
    private final class CapturingWriter: MovieWriting, @unchecked Sendable {
        let size: CGSize
        var output: CVPixelBuffer?
        init(size: CGSize) { self.size = size }

        func appendVideo(at time: CMTime, render: (CVPixelBuffer) -> Void) {
            output = makeBuffer(width: Int(size.width), height: Int(size.height), gray: 128)
            render(output!)
        }
        func appendAudio(_ sample: CMSampleBuffer) {}
        func finish(_ completion: @escaping @Sendable (URL?) -> Void) { completion(nil) }
    }

    @Test func turnedDeviceIsLetterboxedNotStretched() throws {
        let prefs = Preferences(frame: .none)
        let portrait = CGSize(width: 1179, height: 2556)
        let canvas = FrameRenderer.canvasSize(layout: DeviceLayout(screenPixels: portrait, flip: false),
                                              prefs: prefs, maxLongEdge: 3840)
        let writer = CapturingWriter(size: canvas)
        let job = RecordingJob(writer: writer, prefs: prefs, canvas: canvas)

        // A white landscape picture arrives in a portrait recording.
        job.appendVideo(makeBuffer(width: 2556, height: 1179, gray: 255), at: CMTime(value: 1, timescale: 60))
        let output = try #require(writer.output)

        let middle = pixel(output, x: Int(canvas.width) / 2, y: Int(canvas.height) / 2)
        let top = pixel(output, x: Int(canvas.width) / 2, y: 4)
        #expect(middle > 240)   // the picture, centered
        #expect(top < 10)       // black above it, where a stretched picture would be white
    }
}

private func makeBuffer(width: Int, height: Int, gray: UInt8) -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    CVPixelBufferCreate(nil, width, height, kCVPixelFormatType_32BGRA,
                        [kCVPixelBufferIOSurfacePropertiesKey: [:]] as CFDictionary, &buffer)
    let pixels = buffer!
    CVPixelBufferLockBaseAddress(pixels, [])
    let base = CVPixelBufferGetBaseAddress(pixels)!.assumingMemoryBound(to: UInt8.self)
    let row = CVPixelBufferGetBytesPerRow(pixels)
    for y in 0..<height {
        for x in 0..<width {
            let p = base + y * row + x * 4
            p[0] = gray; p[1] = gray; p[2] = gray; p[3] = 255
        }
    }
    CVPixelBufferUnlockBaseAddress(pixels, [])
    return pixels
}

/// The red channel at (x, y), counted from the top.
private func pixel(_ buffer: CVPixelBuffer, x: Int, y: Int) -> UInt8 {
    CVPixelBufferLockBaseAddress(buffer, .readOnly)
    defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
    let base = CVPixelBufferGetBaseAddress(buffer)!.assumingMemoryBound(to: UInt8.self)
    return base[y * CVPixelBufferGetBytesPerRow(buffer) + x * 4 + 2]
}
