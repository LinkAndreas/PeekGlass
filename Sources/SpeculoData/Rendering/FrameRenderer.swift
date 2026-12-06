import CoreGraphics
import CoreImage
import CoreVideo
import ImageIO
import SpeculoDomain
import SpeculoShared

/// Composites a screen image into the device frame, on a transparent canvas exactly as the
/// window shows it, or styled: on a background with padding, a shadow and a canvas shape.
/// A plain capture with no frame passes the screen through untouched.
///
/// The static parts (background, shadow, bezel, screen mask, cutout) are drawn once with Core
/// Graphics and cached, so per-frame work during recording is a single GPU blend.
/// Not thread-safe: use one instance per queue.
final class FrameRenderer: @unchecked Sendable {
    let context = CIContext(options: [.cacheIntermediates: false])
    let statusBar = StatusBarPainter()
    static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    private struct Key: Equatable {
        let canvas: CGSize
        let layout: DeviceLayout
        let frame: RGBA?
        let style: CaptureStyle
    }

    private var key: Key?
    private var template = CIImage.empty()
    private var mask = CIImage.empty()
    private var overlay = CIImage.empty()
    private var screenRect = CGRect.zero

    /// Output size in pixels, at the device's native resolution unless capped. Always even.
    static func canvasSize(layout: DeviceLayout, prefs: Preferences, maxLongEdge: CGFloat) -> CGSize {
        let content = prefs.captureStyle.compose(content: layout.contentSize(bezel: prefs.showBezel)).canvas
        let scale = min(1, maxLongEdge / max(content.width, content.height))
        return CGSize(width: max(2, (content.width * scale / 2).rounded() * 2),
                      height: max(2, (content.height * scale / 2).rounded() * 2))
    }

    func render(screen: CIImage, layout: DeviceLayout, prefs: Preferences, canvas: CGSize) -> CIImage {
        let canvasRect = CGRect(origin: .zero, size: canvas)

        guard prefs.showBezel || !prefs.captureStyle.isPlain else {
            return Self.place(screen, in: canvasRect, canvasHeight: canvas.height).cropped(to: canvasRect)
        }

        let newKey = Key(canvas: canvas, layout: layout, frame: prefs.frameColor, style: prefs.captureStyle)
        if newKey != key {
            rebuild(layout: layout, prefs: prefs, canvas: canvas)
            key = newKey
        }

        let placed = Self.place(screen, in: screenRect, canvasHeight: canvas.height)
        let blended = placed.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: template,
            kCIInputMaskImageKey: mask
        ])
        return overlay.composited(over: blended).cropped(to: canvasRect)
    }

    /// The device's picture as captures use it: with the custom status bar if one is chosen.
    func screen(_ buffer: CVPixelBuffer, layout: DeviceLayout, prefs: Preferences) -> CIImage {
        let screen = CIImage(cvPixelBuffer: buffer)
        guard prefs.overridesStatusBar else { return screen }
        return statusBar.paint(prefs.statusBar, over: screen, buffer: buffer, layout: layout)
    }

    func cgImage(_ image: CIImage, size: CGSize) -> CGImage? {
        context.createCGImage(image, from: CGRect(origin: .zero, size: size), format: .RGBA8, colorSpace: Self.colorSpace)
    }

    // MARK: Static layers

    private func rebuild(layout: DeviceLayout, prefs: Preferences, canvas: CGSize) {
        let bezel = prefs.showBezel
        let style = prefs.captureStyle
        let device = Self.deviceRect(layout: layout, prefs: prefs, canvas: canvas)
        let g = layout.geometry(in: device, bezel: bezel)
        screenRect = g.screen
        let color = prefs.bezelColor
        let background = style.isPlain ? nil : Self.backgroundImage(style.background)

        template = Self.draw(canvas) { ctx in
            if !style.isPlain {
                Self.fillBackground(style.background, image: background, in: canvas, ctx)
                if style.shadow { Self.dropShadow(of: bezel ? g.outerPath : g.screenPath, device: device, ctx) }
            }
            guard bezel else {
                ctx.addPath(g.screenPath)
                ctx.setFillColor(CGColor(gray: 0, alpha: 1))
                ctx.fillPath()
                return
            }
            ctx.addPath(g.outerPath)
            ctx.setFillColor(color.cgColor)
            ctx.fillPath()

            ctx.addPath(g.edgePath)
            ctx.setStrokeColor(color.edge.cgColor)
            ctx.setLineWidth(g.edgeWidth)
            ctx.strokePath()

            if let button = g.homeButton {
                ctx.setFillColor(color.shade.cgColor)
                ctx.fillEllipse(in: button)
                ctx.setStrokeColor(color.edge.cgColor)
                ctx.setLineWidth(max(1, g.edgeWidth * 0.6))
                ctx.strokeEllipse(in: button)
            }

            ctx.addPath(g.screenPath)
            ctx.setFillColor(CGColor(gray: 0, alpha: 1))
            ctx.fillPath()
        }

        mask = Self.draw(canvas) { ctx in
            ctx.setFillColor(CGColor(gray: 0, alpha: 1))
            ctx.fill(CGRect(origin: .zero, size: canvas))
            ctx.addPath(g.screenPath)
            ctx.setFillColor(CGColor(gray: 1, alpha: 1))
            ctx.fillPath()
        }

        overlay = Self.draw(canvas) { ctx in
            guard bezel, let cutout = g.cutoutPath else { return }
            ctx.addPath(g.screenPath)
            ctx.clip()
            ctx.addPath(cutout)
            ctx.setFillColor(CGColor(gray: 0, alpha: 1))
            ctx.fillPath()
        }
    }

    // MARK: Style

    /// The device's rect on `canvas` (top-left origin), centred so even-pixel rounding of the
    /// canvas never shifts it.
    static func deviceRect(layout: DeviceLayout, prefs: Preferences, canvas: CGSize) -> CGRect {
        let composition = prefs.captureStyle.compose(content: layout.contentSize(bezel: prefs.showBezel))
        guard composition.canvas.width > 0 else { return CGRect(origin: .zero, size: canvas) }
        let scale = canvas.width / composition.canvas.width
        let size = CGSize(width: composition.device.width * scale, height: composition.device.height * scale)
        return CGRect(x: (canvas.width - size.width) / 2, y: (canvas.height - size.height) / 2,
                      width: size.width, height: size.height)
    }

    private static func backgroundImage(_ background: CaptureBackground) -> CGImage? {
        guard case .image(let url) = background,
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceShouldCache: true] as CFDictionary)
    }

    private static func fillBackground(_ background: CaptureBackground, image: CGImage?, in size: CGSize,
                                       _ ctx: CGContext) {
        let rect = CGRect(origin: .zero, size: size)
        switch background {
        case .none:
            break
        case .color(let color):
            ctx.setFillColor(color.cgColor)
            ctx.fill(rect)
        case .gradient(let preset):
            let colors = preset.colors.map(\.cgColor) as CFArray
            guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: nil) else { return }
            ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height),
                                   options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        case .image:
            guard let image else { return }
            // Aspect fill. The context is flipped for top-left geometry; images draw upright
            // in the unflipped space, and the centred rect is the same in both.
            let scale = max(size.width / CGFloat(image.width), size.height / CGFloat(image.height))
            let drawn = CGSize(width: CGFloat(image.width) * scale, height: CGFloat(image.height) * scale)
            ctx.saveGState()
            ctx.translateBy(x: 0, y: size.height)
            ctx.scaleBy(x: 1, y: -1)
            ctx.interpolationQuality = .high
            ctx.draw(image, in: CGRect(x: (size.width - drawn.width) / 2, y: (size.height - drawn.height) / 2,
                                       width: drawn.width, height: drawn.height))
            ctx.restoreGState()
        }
    }

    /// A soft shadow below the device. Shadow offsets are in unflipped space, so negative is down.
    private static func dropShadow(of path: CGPath, device: CGRect, _ ctx: CGContext) {
        let long = max(device.width, device.height)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: -long * 0.012), blur: long * 0.04,
                      color: CGColor(gray: 0, alpha: 0.38))
        ctx.addPath(path)
        ctx.setFillColor(CGColor(gray: 0, alpha: 1))
        ctx.fillPath()
        ctx.restoreGState()
    }

    // MARK: Helpers

    /// Draws with a top-left origin (matching DeviceGeometry) and returns a CIImage.
    private static func draw(_ size: CGSize, _ body: (CGContext) -> Void) -> CIImage {
        guard let ctx = CGContext(data: nil, width: Int(size.width), height: Int(size.height),
                                  bitsPerComponent: 8, bytesPerRow: 0, space: colorSpace,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return .empty() }
        ctx.translateBy(x: 0, y: size.height)
        ctx.scaleBy(x: 1, y: -1)
        body(ctx)
        guard let image = ctx.makeImage() else { return .empty() }
        return CIImage(cgImage: image)
    }

    /// Positions `image` at a top-left-origin rect inside a bottom-left-origin canvas.
    private static func place(_ image: CIImage, in rect: CGRect, canvasHeight: CGFloat) -> CIImage {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0 else { return image }
        let target = CGRect(x: rect.minX, y: canvasHeight - rect.maxY, width: rect.width, height: rect.height)
        let transform = CGAffineTransform(translationX: target.minX, y: target.minY)
            .scaledBy(x: target.width / extent.width, y: target.height / extent.height)
            .translatedBy(x: -extent.minX, y: -extent.minY)
        return image.transformed(by: transform)
    }
}
