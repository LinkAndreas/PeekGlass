import Foundation

/// A display resolution regardless of orientation: the key that identifies a display.
public struct PixelSize: Hashable, Sendable {
    public let short: Int
    public let long: Int

    public init(_ a: Int, _ b: Int) {
        short = min(a, b)
        long = max(a, b)
    }

    public init(_ size: CGSize) {
        self.init(Int(size.width.rounded()), Int(size.height.rounded()))
    }

    public var aspect: CGFloat { CGFloat(long) / CGFloat(max(short, 1)) }
}
