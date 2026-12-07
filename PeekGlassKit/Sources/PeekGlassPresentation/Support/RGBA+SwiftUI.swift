import SwiftUI
import PeekGlassDomain

extension RGBA {
    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha) }
}

extension RGBA {
    /// The color in sRGB; colors that can't be converted become black.
    init(_ color: Color) {
        let ns = NSColor(color).usingColorSpace(.sRGB) ?? .black
        self.init(red: Double(ns.redComponent), green: Double(ns.greenComponent), blue: Double(ns.blueComponent))
    }
}

extension RGBA {
    /// A check mark drawn on this color: dark on light colors, white on dark ones.
    var checkInk: Color { luminance > 0.6 ? Color(white: 0.12) : .white }
}
