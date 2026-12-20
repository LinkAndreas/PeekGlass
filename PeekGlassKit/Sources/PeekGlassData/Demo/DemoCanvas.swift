import AppKit
import CoreText

/// A bitmap to draw a demo scene on, measured from the top left like a screen, with the few
/// shapes the scenes are made of: gradients, frosted panels, text and SF Symbols.
struct DemoCanvas {
    let context: CGContext
    let width: CGFloat
    let height: CGFloat
    /// Whether the picture is a phone's (tall and narrow) rather than a tablet's.
    let isPhone: Bool

    private let space = CGColorSpace(name: CGColorSpace.sRGB)!

    init(width: Int, height: Int) {
        context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!
        self.width = CGFloat(width)
        self.height = CGFloat(height)
        isPhone = CGFloat(max(width, height)) / CGFloat(min(width, height)) >= 1.6
    }

    var shortSide: CGFloat { min(width, height) }
    var size: CGSize { CGSize(width: width, height: height) }

    /// The width a phone-shaped column of content gets: the whole screen on a phone, a column
    /// in the middle on a tablet, so a phone layout keeps its proportions there.
    var columnWidth: CGFloat { isPhone ? shortSide : min(width, height / 2.17 * 1.25) }
    /// One percent of `columnWidth`, the unit the scenes are laid out in.
    var unit: CGFloat { columnWidth / 100 }

    /// Where the status bar's middle is: level with the Dynamic Island on a phone.
    var statusBarMidY: CGFloat { isPhone ? shortSide * 0.075 : shortSide * 0.026 }

    func makeImage() -> CGImage { context.makeImage()! }

    // MARK: Fills

    /// `rect` measured from the top, as everywhere here, turned into Core Graphics' bottom-up space.
    func flipped(_ rect: CGRect) -> CGRect {
        CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
    }

    func color(_ hex: UInt32, alpha: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }

    func gradient(_ colors: [CGColor], locations: [CGFloat]? = nil) -> CGGradient {
        CGGradient(colorsSpace: space, colors: colors as CFArray, locations: locations)!
    }

    /// Fills `rect` (the whole canvas when nil) with a gradient from `start` to `end`, both
    /// given as fractions of the rect from its top left.
    func fillLinear(_ colors: [CGColor], in rect: CGRect? = nil, radius: CGFloat = 0,
                    from start: CGPoint = CGPoint(x: 0, y: 0), to end: CGPoint = CGPoint(x: 1, y: 1),
                    locations: [CGFloat]? = nil) {
        let rect = rect ?? CGRect(origin: .zero, size: size)
        context.saveGState()
        context.addPath(CGPath(roundedRect: flipped(rect), cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.clip()
        let point = { (p: CGPoint) in CGPoint(x: rect.minX + p.x * rect.width, y: self.height - (rect.minY + p.y * rect.height)) }
        context.drawLinearGradient(gradient(colors, locations: locations), start: point(start), end: point(end),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        context.restoreGState()
    }

    /// A soft round glow of `color`, fading out at `radius`.
    func glow(_ color: CGColor, at center: CGPoint, radius: CGFloat) {
        let clear = color.copy(alpha: 0)!
        let center = CGPoint(x: center.x, y: height - center.y)
        context.drawRadialGradient(gradient([color, clear]), startCenter: center, startRadius: 0,
                                   endCenter: center, endRadius: radius, options: [])
    }

    func fill(_ rect: CGRect, radius: CGFloat, _ color: CGColor) {
        context.addPath(CGPath(roundedRect: flipped(rect), cornerWidth: min(radius, rect.width / 2, rect.height / 2),
                               cornerHeight: min(radius, rect.width / 2, rect.height / 2), transform: nil))
        context.setFillColor(color)
        context.fillPath()
    }

    func fillCircle(center: CGPoint, radius: CGFloat, _ color: CGColor) {
        fill(CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2), radius: radius, color)
    }

    /// A pane of frosted glass, like a widget or the Dock.
    func frosted(_ rect: CGRect, radius: CGFloat, dark: Bool = false) {
        fill(rect, radius: radius, dark ? CGColor(gray: 0, alpha: 0.28) : CGColor(gray: 1, alpha: 0.2))
        context.addPath(CGPath(roundedRect: flipped(rect).insetBy(dx: unit * 0.12, dy: unit * 0.12),
                               cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.setStrokeColor(CGColor(gray: 1, alpha: dark ? 0.16 : 0.32))
        context.setLineWidth(unit * 0.24)
        context.strokePath()
    }

    /// An arc of a ring gauge, going clockwise from the top for `fraction` of the way round.
    func ring(center: CGPoint, radius: CGFloat, lineWidth: CGFloat, fraction: CGFloat, _ color: CGColor) {
        let center = CGPoint(x: center.x, y: height - center.y)
        context.setLineWidth(lineWidth)
        context.setLineCap(.round)
        context.setStrokeColor(color.copy(alpha: color.alpha * 0.3)!)
        context.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.strokePath()
        context.setStrokeColor(color)
        context.addArc(center: center, radius: radius, startAngle: .pi / 2, endAngle: .pi / 2 - .pi * 2 * fraction, clockwise: true)
        context.strokePath()
    }

    /// The bar at the bottom of the screen for going home.
    func homeIndicator(light: Bool = true) {
        let barWidth = min(width * 0.36, unit * 36)
        let bar = CGRect(x: (width - barWidth) / 2, y: height - shortSide * 0.024, width: barWidth, height: shortSide * 0.013)
        fill(bar, radius: bar.height / 2, CGColor(gray: light ? 1 : 0, alpha: 0.85))
    }

    // MARK: Text and symbols

    enum Alignment { case left, center, right }

    /// Draws `text` with its baseline at `baseline` and returns its width.
    @discardableResult
    func text(_ text: String, size: CGFloat, weight: NSFont.Weight = .regular, rounded: Bool = false,
              color: CGColor = CGColor(gray: 1, alpha: 1), x: CGFloat, baseline: CGFloat,
              alignment: Alignment = .left, monospacedDigits: Bool = false) -> CGFloat {
        var font = monospacedDigits ? NSFont.monospacedDigitSystemFont(ofSize: size, weight: weight)
                                    : NSFont.systemFont(ofSize: size, weight: weight)
        if rounded, let descriptor = font.fontDescriptor.withDesign(.rounded) {
            font = NSFont(descriptor: descriptor, size: size) ?? font
        }
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor(cgColor: color) ?? .white]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        let left = switch alignment {
        case .left: x
        case .center: x - lineWidth / 2
        case .right: x - lineWidth
        }
        context.textPosition = CGPoint(x: left, y: height - baseline)
        CTLineDraw(line, context)
        return lineWidth
    }

    /// Draws an SF Symbol centered on `center`, in `colors` (one per layer of the symbol).
    func symbol(_ name: String, size: CGFloat, weight: NSFont.Weight = .semibold, colors: [NSColor] = [.white],
                center: CGPoint) {
        let configuration = NSImage.SymbolConfiguration(pointSize: size, weight: weight)
            .applying(NSImage.SymbolConfiguration(paletteColors: colors))
        guard let image = NSImage(systemSymbolName: name, accessibilityDescription: nil)?
            .withSymbolConfiguration(configuration) else { return }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        let imageSize = image.size
        image.draw(in: CGRect(x: center.x - imageSize.width / 2, y: height - center.y - imageSize.height / 2,
                              width: imageSize.width, height: imageSize.height))
        NSGraphicsContext.restoreGraphicsState()
    }

    /// Signal, Wi-Fi and battery at the right of the status bar, and the time at the left
    /// unless `time` is nil (the lock screen shows it large instead).
    func statusBar(time: String?, dark: Bool = false) {
        let ink: NSColor = dark ? .black : .white
        let size = shortSide * (isPhone ? 0.042 : 0.018)
        let midY = statusBarMidY
        // The island sits between the two sides on a phone, so each keeps to its own quarter.
        let inset = isPhone ? shortSide * 0.11 : shortSide * 0.04
        if let time {
            text(time, size: size, weight: .semibold, color: ink.cgColor, x: isPhone ? shortSide * 0.21 : inset,
                 baseline: midY + size * 0.36, alignment: isPhone ? .center : .left)
        }
        let step = size * 1.55
        let right = width - inset
        symbol("battery.75percent", size: size * 0.92, weight: .regular, colors: [ink], center: CGPoint(x: right - size * 0.75, y: midY))
        symbol("wifi", size: size * 0.82, colors: [ink], center: CGPoint(x: right - size * 0.75 - step * 1.15, y: midY))
        symbol("cellularbars", size: size * 0.82, colors: [ink], center: CGPoint(x: right - size * 0.75 - step * 2.15, y: midY))
    }
}
