import CoreGraphics
import SwiftUI
import PeekGlassDomain

/// Drawable shapes for the domain's device geometry, shared by the window and the exports so
/// both draw exactly the same device. Corners are continuous, like Apple's hardware.
extension DeviceGeometry {
    public var outerPath: CGPath { Self.path(outer, outerRadius) }
    public var edgePath: CGPath { Self.path(edgeRect, edgeRadius) }
    public var screenPath: CGPath { Self.path(screen, screenRadius) }
    public var cutoutPath: CGPath? { cutout.map { Self.path($0.rect, $0.cornerRadius) } }

    private static func path(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
        Path(roundedRect: rect, cornerRadius: max(0, radius), style: .continuous).cgPath
    }
}
