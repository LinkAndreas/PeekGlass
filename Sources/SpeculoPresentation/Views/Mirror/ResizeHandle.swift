import SwiftUI

/// One draggable side or corner of the device. Invisible until the pointer is over it; then
/// the resize cursor shows and that part of the outline lights up.
struct ResizeHandle: View {
    let edge: ResizeEdge
    let outline: CGRect
    let cornerRadius: CGFloat
    let window: WindowController

    @State private var active = false
    @State private var dragging = false

    /// Width of the band along the outline that reacts to the pointer.
    private let band: CGFloat = 12

    var body: some View {
        let shape = Path(roundedRect: outline, cornerRadius: cornerRadius, style: .continuous)
        let region = Path(edge.region(around: outline, cornerSize: max(cornerRadius, 20), reach: band))
        let hitArea = shape.strokedPath(StrokeStyle(lineWidth: band)).intersection(region)

        shape
            .stroke(.white.opacity(0.55), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            .mask(region.fill())
            .opacity(active || dragging ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: active || dragging)
            .contentShape(hitArea)
            .onContinuousHover { phase in
                switch phase {
                case .active:
                    active = true
                    edge.cursor.set()
                case .ended:
                    active = false
                    if !dragging { NSCursor.arrow.set() }
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        dragging = true
                        edge.cursor.set()
                        window.resize(dragging: edge)
                    }
                    .onEnded { _ in
                        dragging = false
                        window.endResize()
                        if !active { NSCursor.arrow.set() }
                    }
            )
            .accessibilityHidden(true)
    }
}
