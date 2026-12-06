import CoreGraphics

/// Where a clean status bar goes on a device's screen, in screen pixels (top-left origin),
/// following iOS: on Face ID iPhones the time sits left of the Dynamic Island or notch and the
/// icons right of it; on Home-button iPhones the time is centred; on iPad the time is at the
/// leading edge. iPhones hide the status bar in landscape, so there is none then.
public struct StatusBarLayout: Equatable, Sendable {
    /// The strip the status bar occupies.
    public let band: CGRect
    /// The areas painted over to hide the device's own status bar, clear of the cutout.
    public let patches: [CGRect]
    /// Centre of the time, or its leading edge's midpoint when `timeLeading`.
    public let time: CGPoint
    public let timeLeading: Bool
    /// Trailing edge's midpoint of the signal, Wi-Fi and battery group.
    public let iconsTrailing: CGPoint
    public let fontSize: CGFloat
    /// One iOS point in pixels.
    public let point: CGFloat

    public init?(layout: DeviceLayout) {
        let size = layout.screenPixels
        guard size.width > 0, size.height > 0 else { return nil }
        let isTablet = layout.device.kind == .tablet
        if !isTablet, layout.isLandscape { return nil }

        let screen = CGRect(origin: .zero, size: size)
        let short = min(size.width, size.height)
        let width = size.width
        let geometry = layout.geometry(in: screen, bezel: false)

        if isTablet {
            let pt = short / 834
            let height = 24 * pt
            band = CGRect(x: 0, y: 0, width: width, height: height)
            patches = [band]
            time = CGPoint(x: 20 * pt, y: height / 2)
            timeLeading = true
            iconsTrailing = CGPoint(x: width - 20 * pt, y: height / 2)
            fontSize = 12 * pt
            point = pt
        } else if let cutout = geometry.cutout?.rect {
            let pt = short / 393
            // Dynamic Island: a 54 pt bar centred on the island. Notch: a 47 pt bar.
            let isIsland = cutout.minY > 0
            let height = isIsland ? cutout.maxY + cutout.minY / 2 : max(47 * pt, cutout.maxY + 12 * pt)
            let middle = isIsland ? cutout.midY : height * 0.55
            let gap = 6 * pt
            band = CGRect(x: 0, y: 0, width: width, height: height)
            patches = [
                CGRect(x: 0, y: 0, width: max(0, cutout.minX - gap), height: height),
                CGRect(x: cutout.maxX + gap, y: 0, width: max(0, width - cutout.maxX - gap), height: height)
            ]
            time = CGPoint(x: cutout.minX / 2 + 4 * pt, y: middle)
            timeLeading = false
            iconsTrailing = CGPoint(x: width - (width - cutout.maxX) / 2 + 30 * pt, y: middle)
            fontSize = 17 * pt
            point = pt
        } else {
            let pt = short / 375
            let height = 20 * pt
            band = CGRect(x: 0, y: 0, width: width, height: height)
            patches = [band]
            time = CGPoint(x: width / 2, y: height / 2)
            timeLeading = false
            iconsTrailing = CGPoint(x: width - 6 * pt, y: height / 2)
            fontSize = 12 * pt
            point = pt
        }
    }
}
