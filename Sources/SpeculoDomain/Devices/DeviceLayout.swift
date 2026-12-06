import Foundation
import CoreGraphics // geometry value types only (CGRect, CGSize); their Equatable conformances live here

/// Where each part of the device is drawn, in a top-left-origin coordinate space.
/// Plain rectangles and radii: drawing them is up to the outer layers.
public struct DeviceGeometry: Equatable, Sendable {
    public let outer: CGRect
    public let outerRadius: CGFloat
    public let screen: CGRect
    public let screenRadius: CGFloat
    /// The polished edge: a stroke of `edgeWidth` along `edgeRect`.
    public let edgeRect: CGRect
    public let edgeRadius: CGFloat
    public let edgeWidth: CGFloat
    /// Drawn clipped to the screen.
    public let cutout: RoundedRect?
    public let homeButton: CGRect?
}

public struct RoundedRect: Equatable, Sendable {
    public let rect: CGRect
    public let cornerRadius: CGFloat
}

/// A device at its current orientation. Shared by the live window and all exports
/// so framed captures look exactly like the window.
public struct DeviceLayout: Sendable, Equatable {
    public let device: ResolvedDisplay
    public let screenPixels: CGSize
    public let flip: Bool

    private var frame: DeviceFrame { device.frame }

    public init(screenPixels: CGSize, flip: Bool) {
        self.device = DeviceCatalog.resolve(screenPixels)
        self.screenPixels = screenPixels
        self.flip = flip
    }

    public var isLandscape: Bool { screenPixels.width > screenPixels.height }
    private var unit: CGFloat { min(screenPixels.width, screenPixels.height) }

    private struct Insets { var top, left, bottom, right: CGFloat }

    private var insets: Insets {
        let s = frame.side * unit, t = frame.top * unit, b = frame.bottom * unit
        guard isLandscape else { return Insets(top: t, left: s, bottom: b, right: s) }
        // Landscape: the device's top edge sits on the left (or on the right when flipped).
        return flip
            ? Insets(top: s, left: b, bottom: s, right: t)
            : Insets(top: s, left: t, bottom: s, right: b)
    }

    public var outerSize: CGSize {
        let i = insets
        return CGSize(width: screenPixels.width + i.left + i.right, height: screenPixels.height + i.top + i.bottom)
    }

    public func contentSize(bezel: Bool) -> CGSize { bezel ? outerSize : screenPixels }

    /// Real-world size in inches, so switching between the displays of a device (an iPhone Duo
    /// folded and unfolded) keeps its scale on screen.
    public func physicalSize(bezel: Bool) -> CGSize {
        let pixels = contentSize(bezel: bezel)
        return CGSize(width: pixels.width / frame.ppi, height: pixels.height / frame.ppi)
    }

    /// Aspect-fits the device into `rect`.
    public func geometry(in rect: CGRect, bezel: Bool) -> DeviceGeometry {
        let content = contentSize(bezel: bezel)
        let scale = max(0.0001, min(rect.width / content.width, rect.height / content.height))
        let size = CGSize(width: content.width * scale, height: content.height * scale)
        let outer = CGRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2,
                           width: size.width, height: size.height)

        let i = bezel ? insets : Insets(top: 0, left: 0, bottom: 0, right: 0)
        let screen = CGRect(x: outer.minX + i.left * scale, y: outer.minY + i.top * scale,
                            width: screenPixels.width * scale, height: screenPixels.height * scale)

        let u = unit * scale
        let screenRadius = frame.screenRadius * u
        let outerRadius = bezel ? frame.outerRadius * u : screenRadius
        let edgeWidth = bezel ? max(1, frame.side * u * 0.1) : 0
        let edgeRect = outer.insetBy(dx: edgeWidth / 2, dy: edgeWidth / 2)

        return DeviceGeometry(
            outer: outer,
            outerRadius: outerRadius,
            screen: screen,
            screenRadius: screenRadius,
            edgeRect: edgeRect,
            edgeRadius: max(0, outerRadius - edgeWidth / 2),
            edgeWidth: edgeWidth,
            cutout: frame.cutout.shape(in: screen, unit: u, landscape: isLandscape, flip: flip),
            homeButton: bezel ? homeButton(screen: screen, scale: scale) : nil
        )
    }

    private func homeButton(screen: CGRect, scale: CGFloat) -> CGRect? {
        guard frame.homeButton else { return nil }
        let inset = frame.bottom * unit * scale
        let d = inset * 0.55
        let center: CGPoint
        if !isLandscape {
            center = CGPoint(x: screen.midX, y: screen.maxY + inset / 2)
        } else if flip {
            center = CGPoint(x: screen.minX - inset / 2, y: screen.midY)
        } else {
            center = CGPoint(x: screen.maxX + inset / 2, y: screen.midY)
        }
        return CGRect(x: center.x - d / 2, y: center.y - d / 2, width: d, height: d)
    }
}
