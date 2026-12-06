/// A color as plain numbers, so frame colors are domain values independent of any UI framework.
public struct RGBA: Equatable, Hashable, Sendable {
    public var red: Double, green: Double, blue: Double, alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red; self.green = green; self.blue = blue; self.alpha = alpha
    }

    public init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    public static let black = RGBA(red: 0, green: 0, blue: 0)
    public static let white = RGBA(red: 1, green: 1, blue: 1)

    public func mixed(with other: RGBA, _ t: Double) -> RGBA {
        RGBA(red: red + (other.red - red) * t, green: green + (other.green - green) * t,
             blue: blue + (other.blue - blue) * t, alpha: alpha)
    }

    public var luminance: Double { 0.2126 * red + 0.7152 * green + 0.0722 * blue }

    /// Subtle polished outer edge: a little lighter on dark frames, a little darker on light ones.
    public var edge: RGBA { luminance > 0.55 ? mixed(with: .black, 0.12) : mixed(with: .white, 0.14) }
    public var shade: RGBA { mixed(with: .black, 0.18) }
}
