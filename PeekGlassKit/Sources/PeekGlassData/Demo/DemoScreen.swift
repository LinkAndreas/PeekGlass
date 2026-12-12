import AppKit
import CoreText
import PeekGlassDomain

/// The picture demo mode shows on the device: a screenshot of your own, or a generated lock
/// screen at the chosen model's exact resolution, so the matching frame is drawn around it.
public struct DemoScreen: @unchecked Sendable {
    public let image: CGImage
    /// The name the pretend device reports, e.g. "iPhone 17 Pro".
    public let deviceName: String

    /// `screenshot` wins when it can be read; its pixel size picks the device frame.
    /// Otherwise `model` names a device from the catalog (iPhone 17 Pro if unknown).
    public init(model: String?, screenshot: URL?) {
        if let screenshot, let image = Self.load(screenshot) {
            self.image = image
            let resolved = DeviceCatalog.resolve(CGSize(width: image.width, height: image.height))
            deviceName = resolved.model?.name ?? (resolved.kind == .tablet ? "iPad" : "iPhone")
            return
        }
        let chosen = DeviceCatalog.models.first { $0.name.caseInsensitiveCompare(model ?? "") == .orderedSame }
            ?? DeviceCatalog.models.first { $0.name == "iPhone 17 Pro" }!
        let pixels = chosen.displays[0].pixels
        image = Self.lockScreen(width: pixels.short, height: pixels.long)
        deviceName = chosen.name
    }

    private static func load(_ url: URL) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }

    /// A calm lock screen: a warm gradient, the time and date, and two glassy cards.
    private static func lockScreen(width: Int, height: Int) -> CGImage {
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                space: space, bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue)!
        let w = CGFloat(width), h = CGFloat(height), unit = w / 100

        let colors = [CGColor(srgbRed: 0.98, green: 0.62, blue: 0.45, alpha: 1),
                      CGColor(srgbRed: 0.86, green: 0.31, blue: 0.45, alpha: 1),
                      CGColor(srgbRed: 0.33, green: 0.17, blue: 0.42, alpha: 1)] as CFArray
        let gradient = CGGradient(colorsSpace: space, colors: colors, locations: [0, 0.5, 1])!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: h), end: CGPoint(x: w, y: 0), options: [])

        // A soft glow behind the clock.
        let glow = CGGradient(colorsSpace: space, colors: [CGColor(gray: 1, alpha: 0.28), CGColor(gray: 1, alpha: 0)] as CFArray,
                              locations: [0, 1])!
        context.drawRadialGradient(glow, startCenter: CGPoint(x: w * 0.3, y: h * 0.78), startRadius: 0,
                                   endCenter: CGPoint(x: w * 0.3, y: h * 0.78), endRadius: w * 0.9, options: [])

        let date = DateFormatter.localizedString(from: Self.demoDate, dateStyle: .full, timeStyle: .none)
        let dateText = date.components(separatedBy: ",").prefix(2).joined(separator: ",")
        draw(dateText, size: unit * 5.2, weight: .semibold, alpha: 0.9, centerX: w / 2, baselineY: h * 0.835, in: context)
        draw("9:41", size: unit * 25, weight: .bold, alpha: 0.95, centerX: w / 2, baselineY: h * 0.73, in: context)

        // Two frosted cards, like widgets.
        let cardWidth = w * 0.82, cardX = (w - cardWidth) / 2
        for (index, height) in [CGFloat(0.12), 0.09].enumerated() {
            let y = h * (index == 0 ? 0.36 : 0.235)
            let rect = CGRect(x: cardX, y: y, width: cardWidth, height: h * height)
            let path = CGPath(roundedRect: rect, cornerWidth: unit * 6, cornerHeight: unit * 6, transform: nil)
            context.addPath(path)
            context.setFillColor(CGColor(gray: 1, alpha: 0.22))
            context.fillPath()
            context.addPath(path)
            context.setStrokeColor(CGColor(gray: 1, alpha: 0.35))
            context.setLineWidth(unit * 0.25)
            context.strokePath()
            // Placeholder lines of text, centered as a pair in the card whatever its height.
            context.setFillColor(CGColor(gray: 1, alpha: 0.55))
            let lineHeights = (unit * 3.2, unit * 2.6), gap = unit * 3.4
            let top = rect.midY + (lineHeights.0 + gap + lineHeights.1) / 2
            let line1 = CGRect(x: rect.minX + unit * 6, y: top - lineHeights.0, width: rect.width * 0.45, height: lineHeights.0)
            let line2 = CGRect(x: rect.minX + unit * 6, y: line1.minY - gap - lineHeights.1, width: rect.width * 0.7, height: lineHeights.1)
            for line in [line1, line2] {
                context.addPath(CGPath(roundedRect: line, cornerWidth: line.height / 2, cornerHeight: line.height / 2, transform: nil))
                context.fillPath()
            }
        }

        // The home indicator.
        let bar = CGRect(x: w * 0.35, y: unit * 2.4, width: w * 0.3, height: unit * 1.2)
        context.addPath(CGPath(roundedRect: bar, cornerWidth: bar.height / 2, cornerHeight: bar.height / 2, transform: nil))
        context.setFillColor(CGColor(gray: 1, alpha: 0.85))
        context.fillPath()

        return context.makeImage()!
    }

    /// Fixed, so every screenshot shows the same day.
    private static let demoDate = DateComponents(calendar: .init(identifier: .gregorian), year: 2026, month: 9, day: 14).date!

    private static func draw(_ text: String, size: CGFloat, weight: NSFont.Weight, alpha: CGFloat,
                             centerX: CGFloat, baselineY: CGFloat, in context: CGContext) {
        var font = NSFont.systemFont(ofSize: size, weight: weight)
        if let rounded = font.fontDescriptor.withDesign(.rounded) { font = NSFont(descriptor: rounded, size: size) ?? font }
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor(white: 1, alpha: alpha)]
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        context.textPosition = CGPoint(x: centerX - width / 2, y: baselineY)
        CTLineDraw(line, context)
    }
}
