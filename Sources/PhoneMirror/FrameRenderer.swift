import CoreGraphics
import CoreImage

/// Composites a screen image into the device frame and backdrop with Core Image.
///
/// The static parts (backdrop, bezel, screen mask, cutout) are drawn once with Core Graphics
/// and cached, so per-frame work during recording is a single GPU blend.
/// Not thread-safe: use one instance per queue.
final class FrameRenderer: @unchecked Sendable {
    let context = CIContext(options: [.cacheIntermediates: false])
    static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    private struct Key: Equatable {
        let canvas: CGSize
        let layout: DeviceLayout
        let prefs: Preferences
    }

    private var key: Key?
    private var template = CIImage.empty()
    private var mask = CIImage.empty()
    private var overlay = CIImage.empty()
    private var screenRect = CGRect.zero

    // MARK: Sizing

    static func paddingUnits(layout: DeviceLayout, prefs: Preferences) -> CGFloat {
        guard !prefs.isRaw else { return 0 }
        let content = layout.contentSize(bezel: prefs.showBezel)
        return CGFloat(prefs.backdropPadding) * min(content.width, content.height)
    }

    /// Output size in pixels, at the device's native resolution unless capped.
    static func canvasSize(layout: DeviceLayout, prefs: Preferences, maxLongEdge: CGFloat) -> CGSize {
        let content = prefs.isRaw ? layout.screenPixels : layout.contentSize(bezel: prefs.showBezel)
        let pad = paddingUnits(layout: layout, prefs: prefs)
        var size = CGSize(width: content.width + 2 * pad, height: content.height + 2 * pad)
        let scale = min(1, maxLongEdge / max(size.width, size.height))
        size = CGSize(width: size.width * scale, height: size.height * scale)
        return CGSize(width: max(2, (size.width / 2).rounded() * 2), height: max(2, (size.height / 2).rounded() * 2))
    }

    // MARK: Rendering

    func render(screen: CIImage, layout: DeviceLayout, prefs: Preferences, canvas: CGSize) -> CIImage {
        let canvasRect = CGRect(origin: .zero, size: canvas)

        if prefs.isRaw {
            let fit = Self.aspectFit(screen.extent.size, in: canvasRect)
            let black = CIImage(color: .black).cropped(to: canvasRect)
            return Self.place(screen, in: fit, canvasHeight: canvas.height).composited(over: black).cropped(to: canvasRect)
        }

        let newKey = Key(canvas: canvas, layout: layout, prefs: prefs)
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

    func pngData(_ image: CIImage) -> Data? {
        context.pngRepresentation(of: image, format: .RGBA8, colorSpace: Self.colorSpace)
    }

    func cgImage(_ image: CIImage, size: CGSize) -> CGImage? {
        context.createCGImage(image, from: CGRect(origin: .zero, size: size), format: .RGBA8, colorSpace: Self.colorSpace)
    }

    // MARK: Static layers

    private func rebuild(layout: DeviceLayout, prefs: Preferences, canvas: CGSize) {
        let content = layout.contentSize(bezel: prefs.showBezel)
        let padUnits = Self.paddingUnits(layout: layout, prefs: prefs)
        let scale = min(canvas.width / (content.width + 2 * padUnits), canvas.height / (content.height + 2 * padUnits))
        let area = CGRect(origin: .zero, size: canvas).insetBy(dx: padUnits * scale, dy: padUnits * scale)
        let g = layout.geometry(in: area, bezel: prefs.showBezel)
        screenRect = g.screen

        template = Self.draw(canvas) { ctx in
            Self.drawBackdrop(prefs, in: ctx, size: canvas)

            let hasShadow = prefs.backdrop != .transparent
            let shadowBlur = min(g.outer.width, g.outer.height) * 0.06

            ctx.saveGState()
            if hasShadow {
                ctx.setShadow(offset: CGSize(width: 0, height: -shadowBlur * 0.35), blur: shadowBlur,
                              color: CGColor(gray: 0, alpha: 0.4))
            }
            ctx.addPath(prefs.showBezel ? g.outerPath : g.screenPath)
            ctx.setFillColor(prefs.showBezel ? prefs.bezelColor.cgColor : CGColor(gray: 0, alpha: 1))
            ctx.fillPath()
            ctx.restoreGState()

            if prefs.showBezel {
                ctx.addPath(g.edgePath)
                ctx.setStrokeColor(prefs.bezelColor.edge.cgColor)
                ctx.setLineWidth(g.edgeWidth)
                ctx.strokePath()

                if let button = g.homeButton {
                    ctx.setFillColor(prefs.bezelColor.shade.cgColor)
                    ctx.fillEllipse(in: button)
                    ctx.setStrokeColor(prefs.bezelColor.edge.cgColor)
                    ctx.setLineWidth(max(1, g.edgeWidth * 0.6))
                    ctx.strokeEllipse(in: button)
                }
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
            guard let cutout = g.cutoutPath else { return }
            ctx.addPath(g.screenPath)
            ctx.clip()
            ctx.addPath(cutout)
            ctx.setFillColor(CGColor(gray: 0, alpha: 1))
            ctx.fillPath()
        }
    }

    private static func drawBackdrop(_ prefs: Preferences, in ctx: CGContext, size: CGSize) {
        switch prefs.backdrop {
        case .transparent:
            break
        case .solid:
            ctx.setFillColor(prefs.backdropColor1.cgColor)
            ctx.fill(CGRect(origin: .zero, size: size))
        case .gradient:
            let colors = [prefs.backdropColor1.cgColor, prefs.backdropColor2.cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0, 1]) {
                ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
        }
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

    private static func aspectFit(_ size: CGSize, in rect: CGRect) -> CGRect {
        let scale = min(rect.width / size.width, rect.height / size.height)
        let fitted = CGSize(width: size.width * scale, height: size.height * scale)
        return CGRect(x: rect.midX - fitted.width / 2, y: rect.midY - fitted.height / 2,
                      width: fitted.width, height: fitted.height)
    }
}
