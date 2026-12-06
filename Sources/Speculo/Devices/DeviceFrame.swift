import CoreGraphics

/// How one display sits in its device. Lengths are fractions of the display's short side,
/// so a frame fits any size the window is drawn at.
struct DeviceFrame: Sendable, Equatable {
    /// Pixels per inch: gives the device its real-world size.
    var ppi: Double
    var screenRadius: CGFloat
    /// Bezel on the long sides of the screen.
    var side: CGFloat
    /// Bezel above and below the screen (in portrait).
    var top: CGFloat
    var bottom: CGFloat
    var outerRadius: CGFloat
    var cutout: Cutout = .none
    var homeButton = false
}

// MARK: - Families
// Most devices share the design of their generation; these keep catalog entries to one line.

extension DeviceFrame {
    /// Dynamic Island iPhones.
    static func island(radius: CGFloat, side: CGFloat = 0.042, ppi: Double = 460) -> DeviceFrame {
        DeviceFrame(ppi: ppi, screenRadius: radius, side: side, top: side, bottom: side,
                    outerRadius: radius + side * 1.1, cutout: .island)
    }

    /// Face ID iPhones with a notch.
    static func notch(radius: CGFloat, side: CGFloat = 0.05, ppi: Double = 460) -> DeviceFrame {
        DeviceFrame(ppi: ppi, screenRadius: radius, side: side, top: side, bottom: side,
                    outerRadius: radius + side * 1.1, cutout: .notch)
    }

    /// Touch ID iPhones: square screen corners, deep bezels above and below.
    static func homeButtonPhone(ppi: Double) -> DeviceFrame {
        DeviceFrame(ppi: ppi, screenRadius: 0, side: 0.075, top: 0.29, bottom: 0.29,
                    outerRadius: 0.16, homeButton: true)
    }

    /// iPads with rounded screen corners and even bezels.
    static func tablet(ppi: Double = 264) -> DeviceFrame {
        DeviceFrame(ppi: ppi, screenRadius: 0.022, side: 0.055, top: 0.055, bottom: 0.055, outerRadius: 0.08)
    }

    /// iPads with a Home button.
    static func homeButtonTablet(ppi: Double = 264) -> DeviceFrame {
        DeviceFrame(ppi: ppi, screenRadius: 0, side: 0.11, top: 0.17, bottom: 0.17,
                    outerRadius: 0.07, homeButton: true)
    }
}
