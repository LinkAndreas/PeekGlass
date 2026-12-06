import CoreGraphics

/// A display resolution regardless of orientation: the key that identifies a display.
struct PixelSize: Hashable, Sendable {
    let short: Int
    let long: Int

    init(_ a: Int, _ b: Int) {
        short = min(a, b)
        long = max(a, b)
    }

    init(_ size: CGSize) {
        self.init(Int(size.width.rounded()), Int(size.height.rounded()))
    }

    var aspect: CGFloat { CGFloat(long) / CGFloat(max(short, 1)) }
}
