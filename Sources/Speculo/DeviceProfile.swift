import CoreGraphics
import SwiftUI

enum Cutout: Sendable, Equatable {
    case none, notch, island
}

/// Physical proportions of a device, all ratios relative to the portrait screen width.
struct DeviceProfile: Sendable, Equatable {
    let name: String
    let ppi: Double
    let screenRadius: CGFloat
    let side: CGFloat
    let top: CGFloat
    let bottom: CGFloat
    let outerRadius: CGFloat
    let cutout: Cutout
    let homeButton: Bool

    /// The two displays of an iPhone Duo: the window follows when it's folded or unfolded.
    var isFoldable: Bool { name.hasPrefix("iPhone Duo") }

    static func match(_ pixels: CGSize) -> DeviceProfile {
        let key = PixelKey(pixels)
        if let profile = table[key] { return profile }
        let aspect = CGFloat(key.long) / CGFloat(max(key.short, 1))
        if aspect < 1.6 { return iPad("iPad", ppi: 264) }
        return DeviceProfile(name: "iPhone", ppi: key.short > 1000 ? 460 : 326,
                             screenRadius: 0.12, side: 0.045, top: 0.045, bottom: 0.045,
                             outerRadius: 0.17, cutout: .none, homeButton: false)
    }

    // MARK: Families

    private static func island(_ name: String, radius: CGFloat, side: CGFloat = 0.042) -> DeviceProfile {
        DeviceProfile(name: name, ppi: 460, screenRadius: radius, side: side, top: side, bottom: side,
                      outerRadius: radius + side * 1.1, cutout: .island, homeButton: false)
    }

    private static func notch(_ name: String, radius: CGFloat, ppi: Double = 460, side: CGFloat = 0.05) -> DeviceProfile {
        DeviceProfile(name: name, ppi: ppi, screenRadius: radius, side: side, top: side, bottom: side,
                      outerRadius: radius + side * 1.1, cutout: .notch, homeButton: false)
    }

    private static func homePhone(_ name: String, ppi: Double) -> DeviceProfile {
        DeviceProfile(name: name, ppi: ppi, screenRadius: 0, side: 0.075, top: 0.29, bottom: 0.29,
                      outerRadius: 0.16, cutout: .none, homeButton: true)
    }

    /// iPhone Duo, from Apple's specs: closed 84.1 × 117.8 mm with a 5.4″ 1398 × 2034 outer display
    /// and its Dynamic Island; open 164.6 × 117.8 mm with a 7.6″ 1878 × 2670 inner display whose
    /// FaceTime camera sits under the screen, so the inner display has no cutout.
    private static let duoOuter = DeviceProfile(name: "iPhone Duo (closed)", ppi: 460, screenRadius: 0.13,
                                                side: 0.041, top: 0.031, bottom: 0.031,
                                                outerRadius: 0.175, cutout: .island, homeButton: false)
    private static let duoInner = DeviceProfile(name: "iPhone Duo (open)", ppi: 430, screenRadius: 0.09,
                                                side: 0.030, top: 0.030, bottom: 0.030,
                                                outerRadius: 0.123, cutout: .none, homeButton: false)

    private static func iPad(_ name: String, ppi: Double) -> DeviceProfile {
        DeviceProfile(name: name, ppi: ppi, screenRadius: 0.022, side: 0.055, top: 0.055, bottom: 0.055,
                      outerRadius: 0.08, cutout: .none, homeButton: false)
    }

    private static func homePad(_ name: String, ppi: Double) -> DeviceProfile {
        DeviceProfile(name: name, ppi: ppi, screenRadius: 0, side: 0.11, top: 0.17, bottom: 0.17,
                      outerRadius: 0.07, cutout: .none, homeButton: true)
    }

    private struct PixelKey: Hashable {
        let short: Int, long: Int
        init(_ size: CGSize) {
            short = Int(min(size.width, size.height).rounded())
            long = Int(max(size.width, size.height).rounded())
        }
        init(_ short: Int, _ long: Int) { self.short = short; self.long = long }
    }

    private static let table: [PixelKey: DeviceProfile] = [
        PixelKey(1206, 2622): island("iPhone 16 Pro / 17 / 17 Pro", radius: 0.154, side: 0.036),
        PixelKey(1320, 2868): island("iPhone 16 Pro Max / 17 Pro Max", radius: 0.141, side: 0.036),
        PixelKey(1260, 2736): island("iPhone Air", radius: 0.148, side: 0.036),
        PixelKey(1179, 2556): island("iPhone 14 Pro / 15 / 15 Pro / 16", radius: 0.140),
        PixelKey(1290, 2796): island("iPhone 14 Pro Max / 15 Plus / 15 Pro Max / 16 Plus", radius: 0.128),
        PixelKey(1170, 2532): notch("iPhone 12 / 13 / 14", radius: 0.121),
        PixelKey(1284, 2778): notch("iPhone 12 Pro Max / 13 Pro Max / 14 Plus", radius: 0.125, ppi: 458),
        PixelKey(1080, 2340): notch("iPhone 12 mini / 13 mini", radius: 0.117, ppi: 476),
        PixelKey(1125, 2436): notch("iPhone X / XS / 11 Pro", radius: 0.104, ppi: 458, side: 0.055),
        PixelKey(1242, 2688): notch("iPhone XS Max / 11 Pro Max", radius: 0.094, ppi: 458, side: 0.055),
        PixelKey(828, 1792): notch("iPhone XR / 11", radius: 0.100, ppi: 326, side: 0.065),
        PixelKey(750, 1334): homePhone("iPhone SE / 8", ppi: 326),
        PixelKey(1242, 2208): homePhone("iPhone 8 Plus", ppi: 401),
        PixelKey(1080, 1920): homePhone("iPhone 8 Plus", ppi: 401),
        PixelKey(640, 1136): homePhone("iPhone SE (1st gen)", ppi: 326),
        PixelKey(1398, 2034): duoOuter,
        PixelKey(1878, 2670): duoInner,
        PixelKey(1668, 2388): iPad("iPad Pro 11\"", ppi: 264),
        PixelKey(1668, 2420): iPad("iPad Pro 11\" (M4)", ppi: 264),
        PixelKey(2048, 2732): iPad("iPad Pro 12.9\"", ppi: 264),
        PixelKey(2064, 2752): iPad("iPad Pro 13\" (M4)", ppi: 264),
        PixelKey(1640, 2360): iPad("iPad Air / iPad", ppi: 264),
        PixelKey(1488, 2266): iPad("iPad mini", ppi: 326),
        PixelKey(1620, 2160): homePad("iPad 10.2\"", ppi: 264),
        PixelKey(1536, 2048): homePad("iPad", ppi: 264),
        PixelKey(1668, 2224): homePad("iPad Pro 10.5\"", ppi: 264)
    ]
}

/// Concrete frame geometry in a top-left-origin coordinate space.
struct DeviceGeometry {
    let outer: CGRect
    let screen: CGRect
    let outerPath: CGPath
    let edgePath: CGPath
    let screenPath: CGPath
    let cutoutPath: CGPath?
    let homeButton: CGRect?
    let screenRadius: CGFloat
    let edgeWidth: CGFloat
}

/// A device at its current orientation. Shared by the live window and all exports
/// so framed captures look exactly like the window.
struct DeviceLayout: Sendable, Equatable {
    let profile: DeviceProfile
    let screenPixels: CGSize
    let flip: Bool

    init(screenPixels: CGSize, flip: Bool) {
        self.profile = .match(screenPixels)
        self.screenPixels = screenPixels
        self.flip = flip
    }

    var isLandscape: Bool { screenPixels.width > screenPixels.height }
    private var unit: CGFloat { min(screenPixels.width, screenPixels.height) }

    private struct Insets { var top, left, bottom, right: CGFloat }

    private var insets: Insets {
        let s = profile.side * unit, t = profile.top * unit, b = profile.bottom * unit
        guard isLandscape else { return Insets(top: t, left: s, bottom: b, right: s) }
        // Landscape: the device's top edge sits on the left (or on the right when flipped).
        return flip
            ? Insets(top: s, left: b, bottom: s, right: t)
            : Insets(top: s, left: t, bottom: s, right: b)
    }

    var outerSize: CGSize {
        let i = insets
        return CGSize(width: screenPixels.width + i.left + i.right, height: screenPixels.height + i.top + i.bottom)
    }

    func contentSize(bezel: Bool) -> CGSize { bezel ? outerSize : screenPixels }

    /// Real-world size in inches, so switching between an iPhone Duo's two displays keeps
    /// the scale of the device on screen.
    func physicalSize(bezel: Bool) -> CGSize {
        let pixels = contentSize(bezel: bezel)
        return CGSize(width: pixels.width / profile.ppi, height: pixels.height / profile.ppi)
    }

    /// Aspect-fits the device into `rect`.
    func geometry(in rect: CGRect, bezel: Bool) -> DeviceGeometry {
        let content = contentSize(bezel: bezel)
        let scale = max(0.0001, min(rect.width / content.width, rect.height / content.height))
        let size = CGSize(width: content.width * scale, height: content.height * scale)
        let outer = CGRect(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2,
                           width: size.width, height: size.height)

        let i = bezel ? insets : Insets(top: 0, left: 0, bottom: 0, right: 0)
        let screen = CGRect(x: outer.minX + i.left * scale, y: outer.minY + i.top * scale,
                            width: screenPixels.width * scale, height: screenPixels.height * scale)

        let u = unit * scale
        let screenRadius = profile.screenRadius * u
        let outerRadius = bezel ? profile.outerRadius * u : screenRadius
        let edgeWidth = bezel ? max(1, profile.side * u * 0.1) : 0
        let edgeRect = outer.insetBy(dx: edgeWidth / 2, dy: edgeWidth / 2)

        return DeviceGeometry(
            outer: outer,
            screen: screen,
            outerPath: Self.rounded(outer, outerRadius),
            edgePath: Self.rounded(edgeRect, max(0, outerRadius - edgeWidth / 2)),
            screenPath: Self.rounded(screen, screenRadius),
            cutoutPath: cutout(in: screen, unit: u),
            homeButton: bezel ? homeButton(screen: screen, scale: scale) : nil,
            screenRadius: screenRadius,
            edgeWidth: edgeWidth
        )
    }

    private func cutout(in screen: CGRect, unit u: CGFloat) -> CGPath? {
        switch profile.cutout {
        case .none:
            return nil
        case .island:
            let w = 0.32 * u, h = 0.094 * u, inset = 0.028 * u
            let rect: CGRect
            if !isLandscape {
                rect = CGRect(x: screen.midX - w / 2, y: screen.minY + inset, width: w, height: h)
            } else if flip {
                rect = CGRect(x: screen.maxX - inset - h, y: screen.midY - w / 2, width: h, height: w)
            } else {
                rect = CGRect(x: screen.minX + inset, y: screen.midY - w / 2, width: h, height: w)
            }
            return Self.rounded(rect, h / 2)
        case .notch:
            // Drawn past the screen edge and clipped to the screen, leaving rounded inner corners.
            let w = 0.536 * u, h = 0.077 * u, r = 0.05 * u
            let rect: CGRect
            if !isLandscape {
                rect = CGRect(x: screen.midX - w / 2, y: screen.minY - r, width: w, height: h + r)
            } else if flip {
                rect = CGRect(x: screen.maxX - h, y: screen.midY - w / 2, width: h + r, height: w)
            } else {
                rect = CGRect(x: screen.minX - r, y: screen.midY - w / 2, width: h + r, height: w)
            }
            return Self.rounded(rect, r)
        }
    }

    private func homeButton(screen: CGRect, scale: CGFloat) -> CGRect? {
        guard profile.homeButton else { return nil }
        let inset = profile.bottom * unit * scale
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

    private static func rounded(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
        Path(roundedRect: rect, cornerRadius: max(0, radius), style: .continuous).cgPath
    }
}
