import CoreGraphics
import CoreImage
import SpeculoDomain
import SpeculoShared

/// Composites a screen image into the device frame on a transparent canvas, exactly as the
/// window shows it. With no frame, the screen is passed through untouched.
///
/// The static parts (bezel, screen mask, cutout) are drawn once with Core Graphics and cached,
/// so per-frame work during recording is a single GPU blend.
/// Not thread-safe: use one instance per queue.
final class FrameRenderer: @unchecked Sendable {
    let context = CIContext(options: [.cacheIntermediates: false])
    static let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    private struct Key: Equatable {
        let canvas: CGSize
        let layout: DeviceLayout
        let frame: FrameStyle
    }

    private var key: Key?
    private var template = CIImage.empty()
    private var mask = CIImage.empty()
    private var overlay = CIImage.empty()
    private var screenRect = CGRect.zero

    /// Output size in pixels, at the device's native resolution unless capped. Always even.
    static func canvasSize(layout: DeviceLayout, prefs: Preferences, maxLongEdge: CGFloat) -> CGSize {
        let content = layout.contentSize(bezel: prefs.showBezel)
        let scale = min(1, maxLongEdge / max(content.width, content.height))
        return CGSize(width: max(2, (content.width * scale / 2).rounded() * 2),
                      height: max(2, (content.height * scale / 2).rounded() * 2))
    }

    func render(screen: CIImage, layout: DeviceLayout, prefs: Preferences, canvas: CGSize) -> CIImage {
        let canvasRect = CGRect(origin: .zero, size: canvas)

        guard prefs.showBezel else {
            return Self.place(screen, in: canvasRect, canvasHeight: canvas.height).cropped(to: canvasRect)
        }

        let newKey = Key(canvas: canvas, layout: layout, frame: prefs.frame)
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

    func cgImage(_ image: CIImage, size: CGSize) -> CGImage? {
        context.createCGImage(image, from: CGRect(origin: .zero, size: size), format: .RGBA8, colorSpace: Self.colorSpace)
    }

    // MARK: Static layers

    private func rebuild(layout: DeviceLayout, prefs: Preferences, canvas: CGSize) {
        let g = layout.geometry(in: CGRect(origin: .zero, size: canvas), bezel: true)
        screenRect = g.screen
        let color = prefs.bezelColor

        template = Self.draw(canvas) { ctx in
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
            guard let cutout = g.cutoutPath else { return }
            ctx.addPath(g.screenPath)
            ctx.clip()
            ctx.addPath(cutout)
            ctx.setFillColor(CGColor(gray: 0, alpha: 1))
            ctx.fillPath()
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
}
