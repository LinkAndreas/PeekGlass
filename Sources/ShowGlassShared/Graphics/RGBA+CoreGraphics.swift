import CoreGraphics
import ShowGlassDomain

extension RGBA {
    public var cgColor: CGColor { CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }
}
