import AppKit
import CoreImage
import CoreVideo
import SpeculoDomain

/// Covers the device's own status bar with a clean one: the chosen time, full signal, Wi-Fi
/// and battery, in the system font and symbols, on the color found behind it. The overlay is
/// cached and only redrawn when that color, the layout or the time changes.
/// Not thread-safe: use one instance per queue.
final class StatusBarPainter {
    private struct Key: Equatable {
        let layout: StatusBarLayout
        let colors: [RGBA]
        let time: String
    }

    private var key: Key?
    private var overlay = CIImage.empty()

    func clean(_ screen: CIImage, buffer: CVPixelBuffer, layout: DeviceLayout, time: String) -> CIImage {
        guard let bar = StatusBarLayout(layout: layout) else { return screen }
        let colors = bar.patches.map { patch in
            Self.sample(buffer, at: CGPoint(x: patch.minX < 1 ? patch.minX + 4 * bar.point : patch.maxX - 4 * bar.point,
                                            y: bar.band.midY))
        }
        let newKey = Key(layout: bar, colors: colors, time: time)
        if newKey != key {
            overlay = Self.draw(bar, colors: colors, time: time, size: layout.screenPixels)
            key = newKey
        }
        return overlay.composited(over: screen)
    }

    // MARK: Drawing

    private static func draw(_ bar: StatusBarLayout, colors: [RGBA], time: String, size: CGSize) -> CIImage {
        let width = Int(size.width), height = Int(size.height)
        guard width > 0, height > 0,
              let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: FrameRenderer.colorSpace,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return .empty() }
        ctx.translateBy(x: 0, y: size.height)
        ctx.scaleBy(x: 1, y: -1)

        for (patch, color) in zip(bar.patches, colors) {
            ctx.setFillColor(color.cgColor)
            ctx.fill(patch)
        }
        // iOS picks dark or light content for the whole bar.
        let background = colors.first ?? .black
        let ink: NSColor = background.luminance > 0.6 ? .black : .white

        let previous = NSGraphicsContext.current
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
        defer { NSGraphicsContext.current = previous }

        drawTime(time, bar: bar, ink: ink)
        drawIcons(bar: bar, ink: ink)

        guard let image = ctx.makeImage() else { return .empty() }
        return CIImage(cgImage: image)
    }

    private static func drawTime(_ time: String, bar: StatusBarLayout, ink: NSColor) {
        let font = NSFont.monospacedDigitSystemFont(ofSize: bar.fontSize, weight: .semibold)
        let text = NSAttributedString(string: time, attributes: [.font: font, .foregroundColor: ink])
        let size = text.size()
        let x = bar.timeLeading ? bar.time.x : bar.time.x - size.width / 2
        text.draw(at: CGPoint(x: x, y: bar.time.y - size.height / 2))
    }

    /// Signal, Wi-Fi and battery from the trailing edge inwards.
    private static func drawIcons(bar: StatusBarLayout, ink: NSColor) {
        let pointSize = bar.fontSize * 0.82
        var trailing = bar.iconsTrailing.x
        for (name, scale) in [("battery.100percent", 1.15), ("wifi", 1.0), ("cellularbars", 1.0)] {
            let configuration = NSImage.SymbolConfiguration(pointSize: pointSize * scale, weight: .semibold)
                .applying(NSImage.SymbolConfiguration(paletteColors: [ink]))
            guard let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
                .withSymbolConfiguration(configuration) else { continue }
            let size = image.size
            let rect = CGRect(x: trailing - size.width, y: bar.iconsTrailing.y - size.height / 2,
                              width: size.width, height: size.height)
            image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            trailing = rect.minX - 5 * bar.point
        }
    }

    // MARK: Sampling

    /// The color at `point` (top-left origin) of a BGRA buffer, quantized so small changes in
    /// the picture don't redraw the overlay.
    private static func sample(_ buffer: CVPixelBuffer, at point: CGPoint) -> RGBA {
        guard CVPixelBufferGetPixelFormatType(buffer) == kCVPixelFormatType_32BGRA else { return .black }
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }
        guard let base = CVPixelBufferGetBaseAddress(buffer) else { return .black }
        let x = min(max(Int(point.x), 0), CVPixelBufferGetWidth(buffer) - 1)
        let y = min(max(Int(point.y), 0), CVPixelBufferGetHeight(buffer) - 1)
        let pixel = base.advanced(by: y * CVPixelBufferGetBytesPerRow(buffer) + x * 4).assumingMemoryBound(to: UInt8.self)
        func quantized(_ value: UInt8) -> Double { (Double(value) / 255 * 64).rounded() / 64 }
        return RGBA(red: quantized(pixel[2]), green: quantized(pixel[1]), blue: quantized(pixel[0]))
    }
}
