import CoreGraphics
import PeekGlassDomain

extension RGBA {
    public var cgColor: CGColor { CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }
}
