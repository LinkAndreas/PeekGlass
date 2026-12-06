import CoreGraphics
import SwiftUI

/// Drawable shapes for the domain's device geometry, shared by the window and the exports so
/// both draw exactly the same device. Corners are continuous, like Apple's hardware.
extension DeviceGeometry {
    var outerPath: CGPath { Self.path(outer, outerRadius) }
    var edgePath: CGPath { Self.path(edgeRect, edgeRadius) }
    var screenPath: CGPath { Self.path(screen, screenRadius) }
    var cutoutPath: CGPath? { cutout.map { Self.path($0.rect, $0.cornerRadius) } }

    private static func path(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
        Path(roundedRect: rect, cornerRadius: max(0, radius), style: .continuous).cgPath
    }
}
