import CoreGraphics
import SwiftUI

/// What the device's hardware takes out of the top of the screen.
/// To add a kind: add a case and its shape in `path`.
enum Cutout: Sendable, Equatable {
    case none, notch, island

    /// The cutout's shape on a screen at `screen`, where `u` is the screen's short side in points.
    /// `landscape` and `flip` say where the device's top edge is.
    func path(in screen: CGRect, unit u: CGFloat, landscape: Bool, flip: Bool) -> CGPath? {
        switch self {
        case .none:
            return nil
        case .island:
            let w = 0.32 * u, h = 0.094 * u, inset = 0.028 * u
            let rect: CGRect
            if !landscape {
                rect = CGRect(x: screen.midX - w / 2, y: screen.minY + inset, width: w, height: h)
            } else if flip {
                rect = CGRect(x: screen.maxX - inset - h, y: screen.midY - w / 2, width: h, height: w)
            } else {
                rect = CGRect(x: screen.minX + inset, y: screen.midY - w / 2, width: h, height: w)
            }
            return Path(roundedRect: rect, cornerRadius: h / 2, style: .continuous).cgPath
        case .notch:
            // Drawn past the screen edge and clipped to the screen, leaving rounded inner corners.
            let w = 0.536 * u, h = 0.077 * u, r = 0.05 * u
            let rect: CGRect
            if !landscape {
                rect = CGRect(x: screen.midX - w / 2, y: screen.minY - r, width: w, height: h + r)
            } else if flip {
                rect = CGRect(x: screen.maxX - h, y: screen.midY - w / 2, width: h + r, height: w)
            } else {
                rect = CGRect(x: screen.minX - r, y: screen.midY - w / 2, width: h + r, height: w)
            }
            return Path(roundedRect: rect, cornerRadius: r, style: .continuous).cgPath
        }
    }
}
