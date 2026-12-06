import AppKit
import SwiftUI
import ShowGlassDomain

/// The colors of the app icon, adapted for light and dark appearance.
enum Brand {
    static let rose = Color(hex: 0xE5506F)
    static let burgundy = Color(hex: 0x8E1F43)
    static let amberLight = Color(hex: 0xFFC870)
    static let amber = Color(hex: 0xF2762C)
    static let windowDot = Color(hex: 0xF7CFC8)

    /// Buttons and selection: the icon's rose, a touch deeper on light backgrounds for contrast.
    static let accent = Color(light: 0xC23A5C, dark: 0xE5506F)

    static let surfaceTop = Color(light: 0xFCF7F0, dark: 0x2B151B)
    static let surfaceBottom = Color(light: 0xF4E8DA, dark: 0x1B0C11)
    static let card = Color(light: 0xFFFFFF, lightAlpha: 0.7, dark: 0xFFFFFF, darkAlpha: 0.06)

    /// Behind the mirror's status messages: the dark background of the icon's dark appearance.
    static let screenTop = Color(hex: 0x3A1820)
    static let screenBottom = Color(hex: 0x1E0C11)

    static let windowGradient = LinearGradient(colors: [rose, burgundy], startPoint: .top, endPoint: .bottom)
    static let phoneGradient = LinearGradient(colors: [amberLight, amber], startPoint: .top, endPoint: .bottom)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(nsColor: NSColor(hex: hex, alpha: alpha))
    }

    init(light: UInt32, lightAlpha: Double = 1, dark: UInt32, darkAlpha: Double = 1) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(hex: dark, alpha: darkAlpha)
                : NSColor(hex: light, alpha: lightAlpha)
        })
    }
}

private extension NSColor {
    convenience init(hex: UInt32, alpha: Double) {
        self.init(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: alpha)
    }
}
