import AppKit
import CoreImage
import CoreVideo
import SpeculoDomain

/// Covers the device's own status bar with a custom one: the chosen time, signal, network and
/// battery, in the system font and symbols, on the color found behind it. The overlay is cached
/// and only redrawn when that color, the layout or the content changes.
/// Not thread-safe: use one instance per queue.
final class StatusBarPainter {
    private struct Key: Equatable {
        let layout: StatusBarLayout
        let colors: [RGBA]
        let content: StatusBarOverride
    }

    private var key: Key?
    private var overlay = CIImage.empty()

    func paint(_ content: StatusBarOverride, over screen: CIImage, buffer: CVPixelBuffer, layout: DeviceLayout) -> CIImage {
        guard let bar = StatusBarLayout(layout: layout) else { return screen }
        let colors = bar.patches.map { patch in
            Self.sample(buffer, at: CGPoint(x: patch.minX < 1 ? patch.minX + 4 * bar.point : patch.maxX - 4 * bar.point,
                                            y: bar.band.midY))
        }
        let newKey = Key(layout: bar, colors: colors, content: content)
        if newKey != key {
            overlay = Self.draw(bar, colors: colors, content: content, size: layout.screenPixels)
            key = newKey
        }
        return overlay.composited(over: screen)
    }

    // MARK: Drawing

    private static func draw(_ bar: StatusBarLayout, colors: [RGBA], content: StatusBarOverride, size: CGSize) -> CIImage {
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

        drawTime(content.time, bar: bar, ink: ink)
        drawIcons(content, bar: bar, ink: ink, in: ctx)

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

    /// Battery, then Wi-Fi or the network's name, then signal or the airplane, from the
    /// trailing edge inwards.
    private static func drawIcons(_ content: StatusBarOverride, bar: StatusBarLayout, ink: NSColor, in ctx: CGContext) {
        let pointSize = bar.fontSize * 0.82
        let midY = bar.iconsTrailing.y
        var trailing = bar.iconsTrailing.x
        let gap = 5 * bar.point

        trailing = drawBattery(content, trailing: trailing, midY: midY, point: bar.point, ink: ink, in: ctx) - gap

        if content.showsWifi {
            trailing = drawSymbol("wifi", value: Double(content.wifiBars) / 3, pointSize: pointSize,
                                  trailing: trailing, midY: midY, ink: ink) - gap
        } else if let label = content.networkLabel {
            let font = NSFont.systemFont(ofSize: bar.fontSize * 0.88, weight: .semibold)
            let text = NSAttributedString(string: label, attributes: [.font: font, .foregroundColor: ink])
            let size = text.size()
            text.draw(at: CGPoint(x: trailing - size.width, y: midY - size.height / 2))
            trailing -= size.width + gap
        }

        if content.airplaneMode {
            _ = drawSymbol("airplane", value: nil, pointSize: pointSize, trailing: trailing, midY: midY, ink: ink)
        } else {
            _ = drawSymbol("cellularbars", value: Double(content.cellularBars) / 4, pointSize: pointSize,
                           trailing: trailing, midY: midY, ink: ink)
        }
    }

    /// Draws an SF Symbol ending at `trailing`; returns its leading edge.
    private static func drawSymbol(_ name: String, value: Double?, pointSize: CGFloat,
                                   trailing: CGFloat, midY: CGFloat, ink: NSColor) -> CGFloat {
        let configuration = NSImage.SymbolConfiguration(pointSize: pointSize, weight: .semibold)
            .applying(NSImage.SymbolConfiguration(paletteColors: [ink]))
        let symbol = value.map { NSImage(systemSymbolName: name, variableValue: $0, accessibilityDescription: nil) }
            ?? NSImage(systemSymbolName: name, accessibilityDescription: nil)
        guard let image = symbol?.withSymbolConfiguration(configuration) else { return trailing }
        let size = image.size
        let rect = CGRect(x: trailing - size.width, y: midY - size.height / 2, width: size.width, height: size.height)
        image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
        return rect.minX
    }

    /// The iOS battery: a rounded body with a cap, filled to the level; green while charging,
    /// red when low. With the percentage, the number is cut out of the body as iOS does.
    /// Returns its leading edge.
    private static func drawBattery(_ content: StatusBarOverride, trailing: CGFloat, midY: CGFloat,
                                    point: CGFloat, ink: NSColor, in ctx: CGContext) -> CGFloat {
        let body = CGRect(x: trailing - 26.5 * point, y: midY - 6.25 * point, width: 25 * point, height: 12.5 * point)
        let cap = CGRect(x: body.maxX + 0.75 * point, y: midY - 2 * point, width: 1.5 * point, height: 4 * point)
        let level = CGFloat(content.batteryLevel) / 100
        let fillColor: NSColor = content.charging ? NSColor(srgbRed: 0.2, green: 0.78, blue: 0.35, alpha: 1)
            : content.batteryIsLow ? NSColor(srgbRed: 1, green: 0.23, blue: 0.19, alpha: 1) : ink

        ctx.saveGState()
        ctx.beginTransparencyLayer(auxiliaryInfo: nil)
        ctx.setFillColor(ink.withAlphaComponent(0.4).cgColor)
        ctx.addPath(CGPath(roundedRect: cap, cornerWidth: 0.75 * point, cornerHeight: 0.75 * point, transform: nil))
        ctx.fillPath()

        if content.showsBatteryPercentage {
            // A solid body, the level in color over a dim rest, the number knocked out.
            let path = CGPath(roundedRect: body, cornerWidth: 4 * point, cornerHeight: 4 * point, transform: nil)
            ctx.addPath(path); ctx.clip()
            ctx.setFillColor(ink.withAlphaComponent(0.4).cgColor)
            ctx.fill(body)
            ctx.setFillColor(fillColor.cgColor)
            ctx.fill(CGRect(x: body.minX, y: body.minY, width: body.width * level, height: body.height))
            ctx.setBlendMode(.destinationOut)
            let font = NSFont.systemFont(ofSize: 10.5 * point, weight: .bold)
            let text = NSAttributedString(string: "\(content.batteryLevel)",
                                          attributes: [.font: font, .foregroundColor: NSColor.black])
            let size = text.size()
            text.draw(at: CGPoint(x: body.midX - size.width / 2, y: body.midY - size.height / 2))
        } else {
            let outline = body.insetBy(dx: 0.5 * point, dy: 0.5 * point)
            ctx.setStrokeColor(ink.withAlphaComponent(0.4).cgColor)
            ctx.setLineWidth(1 * point)
            ctx.addPath(CGPath(roundedRect: outline, cornerWidth: 3.75 * point, cornerHeight: 3.75 * point, transform: nil))
            ctx.strokePath()
            let inner = body.insetBy(dx: 2 * point, dy: 2 * point)
            let filled = CGRect(x: inner.minX, y: inner.minY, width: max(inner.width * level, level > 0 ? 1.5 * point : 0),
                                height: inner.height)
            ctx.setFillColor(fillColor.cgColor)
            ctx.addPath(CGPath(roundedRect: filled, cornerWidth: min(2 * point, filled.width / 2),
                               cornerHeight: 2 * point, transform: nil))
            ctx.fillPath()
            if content.charging {
                // The bolt sits on the body, cut out of the fill with an outline of space.
                let configuration = NSImage.SymbolConfiguration(pointSize: 9 * point, weight: .heavy)
                    .applying(NSImage.SymbolConfiguration(paletteColors: [ink]))
                if let bolt = NSImage(systemSymbolName: "bolt.fill", accessibilityDescription: nil)?
                    .withSymbolConfiguration(configuration) {
                    let size = bolt.size
                    let rect = CGRect(x: body.midX - size.width / 2, y: body.midY - size.height / 2,
                                      width: size.width, height: size.height)
                    ctx.setBlendMode(.destinationOut)
                    bolt.draw(in: rect.insetBy(dx: -1 * point, dy: -1 * point), from: .zero, operation: .destinationOut,
                              fraction: 1, respectFlipped: true, hints: nil)
                    bolt.draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
                }
            }
        }
        ctx.endTransparencyLayer()
        ctx.restoreGState()
        return body.minX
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
