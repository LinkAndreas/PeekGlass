import AppKit

/// A side or corner of the device that can be dragged to resize the window.
/// `horizontal` is -1 (left), 0 or 1 (right); `vertical` is -1 (top), 0 or 1 (bottom).
enum ResizeEdge: CaseIterable, Identifiable {
    case top, bottom, left, right, topLeft, topRight, bottomLeft, bottomRight

    var id: Self { self }

    var horizontal: Int {
        switch self {
        case .left, .topLeft, .bottomLeft: -1
        case .right, .topRight, .bottomRight: 1
        case .top, .bottom: 0
        }
    }

    var vertical: Int {
        switch self {
        case .top, .topLeft, .topRight: -1
        case .bottom, .bottomLeft, .bottomRight: 1
        case .left, .right: 0
        }
    }

    /// This edge's share of the area around `outline`: corners take the rounded corners,
    /// sides the straight parts between them. `reach` extends it past the outline.
    func region(around outline: CGRect, cornerSize: CGFloat, reach: CGFloat) -> CGRect {
        func span(_ side: Int, _ min: CGFloat, _ max: CGFloat) -> (CGFloat, CGFloat) {
            switch side {
            case -1: (min - reach, min + cornerSize)
            case 1: (max - cornerSize, max + reach)
            default: (min + cornerSize, max - cornerSize)
            }
        }
        let x = span(horizontal, outline.minX, outline.maxX)
        let y = span(vertical, outline.minY, outline.maxY)
        return CGRect(x: x.0, y: y.0, width: x.1 - x.0, height: y.1 - y.0)
    }

    var cursor: NSCursor {
        if #available(macOS 15, *) {
            return .frameResize(position: position, directions: .all)
        }
        if horizontal == 0 { return .resizeUpDown }
        if vertical == 0 { return .resizeLeftRight }
        return .crosshair
    }

    @available(macOS 15, *)
    private var position: NSCursor.FrameResizePosition {
        switch self {
        case .top: .top
        case .bottom: .bottom
        case .left: .left
        case .right: .right
        case .topLeft: .topLeft
        case .topRight: .topRight
        case .bottomLeft: .bottomLeft
        case .bottomRight: .bottomRight
        }
    }
}
