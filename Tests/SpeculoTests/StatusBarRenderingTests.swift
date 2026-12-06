import CoreGraphics
import CoreImage
import CoreVideo
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
import SpeculoDomain
@testable import SpeculoData

/// A clean status bar covers the device's own time and icons.
struct StatusBarRenderingTests {
    /// A light screen with a dark block where the device draws its time.
    private func frame(width: Int = 1179, height: Int = 2556) throws -> CVPixelBuffer {
        var buffer: CVPixelBuffer?
        CVPixelBufferCreate(nil, width, height, kCVPixelFormatType_32BGRA,
                            [kCVPixelBufferCGImageCompatibilityKey: true] as CFDictionary, &buffer)
        let pixels = try #require(buffer)
        CVPixelBufferLockBaseAddress(pixels, [])
        let base = try #require(CVPixelBufferGetBaseAddress(pixels)).assumingMemoryBound(to: UInt8.self)
        let row = CVPixelBufferGetBytesPerRow(pixels)
        for y in 0..<height {
            for x in 0..<width {
                let p = base + y * row + x * 4
                let isOldTime = (90...300).contains(x) && (60...110).contains(y)
                p[0] = isOldTime ? 20 : 235; p[1] = isOldTime ? 20 : 228; p[2] = isOldTime ? 20 : 220; p[3] = 255
            }
        }
        CVPixelBufferUnlockBaseAddress(pixels, [])
        return pixels
    }

    private static let variants: [(String, StatusBarOverride)] = [
        ("statusbar", StatusBarOverride()),
        ("statusbar-low", StatusBarOverride(time: "23:58", cellularBars: 1, network: .fiveG, batteryLevel: 12)),
        ("statusbar-charging", StatusBarOverride(airplaneMode: true, wifiBars: 2, batteryLevel: 64, charging: true)),
        ("statusbar-percent", StatusBarOverride(cellularBars: 0, network: .lte, batteryLevel: 81, showsBatteryPercentage: true)),
    ]

    @Test(arguments: 0..<variants.count)
    func coversTheDevicesOwnStatusBar(_ index: Int) throws {
        let (name, bar) = Self.variants[index]
        let renderer = FrameRenderer()
        let prefs = Preferences(frame: .dark, overridesStatusBar: true, statusBar: bar)
        let image = try #require(renderer.screenshot(of: try frame(), prefs: prefs))
        if let folder = ProcessInfo.processInfo.environment["SPECULO_RENDER_DIR"] {
            let url = URL(fileURLWithPath: folder).appendingPathComponent("\(name).png")
            let dest = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
            CGImageDestinationAddImage(dest, image, nil)
            CGImageDestinationFinalize(dest)
        }
        // The old time's left part, now background: in the framed image the screen is inset.
        let layout = DeviceLayout(screenPixels: CGSize(width: 1179, height: 2556), flip: false)
        let screen = layout.geometry(in: CGRect(x: 0, y: 0, width: image.width, height: image.height), bezel: true).screen
        let probe = pixel(image, x: Int(screen.minX) + 95, y: Int(screen.minY) + 62)
        #expect(probe[0] > 200)
    }

    private func pixel(_ image: CGImage, x: Int, y: Int) -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 4)
        let ctx = CGContext(data: &data, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        return data
    }
}
