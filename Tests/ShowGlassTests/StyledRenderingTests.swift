import CoreGraphics
import CoreImage
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
import ShowGlassDomain
@testable import ShowGlassData

/// Styled captures put the device on its background at the composed size.
struct StyledRenderingTests {
    private let screen = CIImage(color: CIColor(red: 0.2, green: 0.6, blue: 0.3)).cropped(to: CGRect(x: 0, y: 0, width: 1179, height: 2556))

    private func render(_ prefs: Preferences) -> CGImage? {
        let renderer = FrameRenderer()
        let layout = DeviceLayout(screenPixels: screen.extent.size, flip: false)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 1600)
        let image = renderer.cgImage(renderer.render(screen: screen, layout: layout, prefs: prefs, canvas: canvas), size: canvas)
        if let image, let folder = ProcessInfo.processInfo.environment["SHOWGLASS_RENDER_DIR"] {
            let url = URL(fileURLWithPath: folder).appendingPathComponent("\(prefs.frame)-\(prefs.captureStyle.aspect).png")
            if let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) {
                CGImageDestinationAddImage(dest, image, nil)
                CGImageDestinationFinalize(dest)
            }
        }
        return image
    }

    private func pixel(_ image: CGImage, x: Int, y: Int) -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 4)
        let ctx = CGContext(data: &data, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        ctx.draw(image, in: CGRect(x: -x, y: -(image.height - 1 - y), width: image.width, height: image.height))
        return data
    }

    @Test(arguments: [FrameStyle.dark, .none], CaptureAspect.allCases)
    func backgroundFillsTheCornersAndScreenStaysInTheMiddle(_ frame: FrameStyle, _ aspect: CaptureAspect) throws {
        let style = CaptureStyle(background: .color(RGBA(hex: 0x1F4FC9)), padding: 0.1, aspect: aspect)
        let image = try #require(render(Preferences(frame: frame, captureStyle: style)))
        if let ratio = aspect.ratio {
            #expect(abs(Double(image.width) / Double(image.height) - ratio) < 0.01)
        }
        #expect(pixel(image, x: 1, y: 1) == [0x1F, 0x4F, 0xC9, 255])
        let middle = pixel(image, x: image.width / 2, y: image.height / 2)
        #expect(middle[1] > middle[0] && middle[1] > middle[2])
    }

    @Test func plainFramedCaptureStaysTransparentAtTheCorners() throws {
        let image = try #require(render(Preferences(frame: .dark)))
        #expect(pixel(image, x: 0, y: 0)[3] == 0)
    }

    @Test func gradientAndShadowRender() throws {
        let style = CaptureStyle(background: .gradient(.sunset), padding: 0.15, shadow: true, aspect: .square)
        _ = try #require(render(Preferences(frame: .light, captureStyle: style)))
    }

    /// A picture background is drawn upright: its top half stays at the top.
    @Test func imageBackgroundIsUpright() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("showglass-bg-\(UUID()).png")
        defer { try? FileManager.default.removeItem(at: url) }
        let ctx = try #require(CGContext(data: nil, width: 40, height: 40, bitsPerComponent: 8, bytesPerRow: 0,
                                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        ctx.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 0, width: 40, height: 20))   // bottom (CG is y-up)
        ctx.setFillColor(CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1))
        ctx.fill(CGRect(x: 0, y: 20, width: 40, height: 20))  // top
        let dest = try #require(CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(dest, try #require(ctx.makeImage()), nil)
        #expect(CGImageDestinationFinalize(dest))

        let style = CaptureStyle(background: .image(url), padding: 0.1, shadow: false, aspect: .square)
        let image = try #require(render(Preferences(frame: .dark, captureStyle: style)))
        #expect(pixel(image, x: 2, y: 2)[0] > 200)
        #expect(pixel(image, x: 2, y: image.height - 3)[2] > 200)
    }
}
