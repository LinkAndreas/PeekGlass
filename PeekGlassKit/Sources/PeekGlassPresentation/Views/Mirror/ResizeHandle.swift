import SwiftUI

/// One draggable corner of the device. Only its small grab area reacts; while the
/// pointer is over it the resize cursor shows and that part of the outline lights up.
struct ResizeHandle: View {
    let edge: ResizeEdge
    let outline: CGRect
    let cornerRadius: CGFloat
    let window: WindowController

    @State private var active = false
    @State private var dragging = false

    var body: some View {
        let grab = edge.grabArea(around: outline, cornerRadius: cornerRadius)
        let shape = Path(roundedRect: outline, cornerRadius: cornerRadius, style: .continuous)

        ZStack(alignment: .topLeading) {
            shape
                .stroke(.white.opacity(0.55), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .mask(Path(grab.insetBy(dx: -2, dy: -2)).fill())
                .opacity(active || dragging ? 1 : 0)
                .animation(.easeOut(duration: 0.15), value: active || dragging)
                .allowsHitTesting(false)

            Color.clear
                .frame(width: grab.width, height: grab.height)
                .contentShape(Rectangle())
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
                .position(x: grab.midX, y: grab.midY)
        }
        .accessibilityHidden(true)
    }
}
