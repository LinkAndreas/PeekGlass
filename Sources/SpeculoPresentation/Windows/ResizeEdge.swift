import AppKit

/// A corner of the device that can be dragged to resize the window. `horizontal` is -1 (left)
/// or 1 (right); `vertical` is -1 (top) or 1 (bottom).
enum ResizeEdge: CaseIterable, Identifiable {
    case topLeft, topRight, bottomLeft, bottomRight

    var id: Self { self }

    var horizontal: Int {
        switch self {
        case .topLeft, .bottomLeft: -1
        case .topRight, .bottomRight: 1
        }
    }

    var vertical: Int {
        switch self {
        case .topLeft, .topRight: -1
        case .bottomLeft, .bottomRight: 1
        }
    }

    /// Where this corner can be grabbed: a square centred on the corner's curve, large enough
    /// to hit easily and small enough to leave the rest of the device for moving the window.
    func grabArea(around outline: CGRect, cornerRadius r: CGFloat) -> CGRect {
        // The curve's midpoint lies 0.29 × r in from both edges of the corner.
        let curveInset = r * (1 - 1 / 2.squareRoot())
        let half = max(12, min(20, r * 0.35))
        let x = horizontal < 0 ? outline.minX + curveInset : outline.maxX - curveInset
        let y = vertical < 0 ? outline.minY + curveInset : outline.maxY - curveInset
        return CGRect(x: x - half, y: y - half, width: 2 * half, height: 2 * half)
    }

    var cursor: NSCursor {
        if #available(macOS 15, *) {
            return .frameResize(position: position, directions: .all)
        }
        return .crosshair
    }

    @available(macOS 15, *)
    private var position: NSCursor.FrameResizePosition {
        switch self {
        case .topLeft: .topLeft
        case .topRight: .topRight
        case .bottomLeft: .bottomLeft
        case .bottomRight: .bottomRight
        }
    }
}
