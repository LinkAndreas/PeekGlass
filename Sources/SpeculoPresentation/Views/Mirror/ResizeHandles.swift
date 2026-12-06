import SwiftUI

/// Lets the device be resized from any side or corner of its outline.
struct ResizeHandles: View {
    let outline: CGRect
    let cornerRadius: CGFloat
    let window: WindowController

    var body: some View {
        ZStack {
            ForEach(ResizeEdge.allCases) { edge in
                ResizeHandle(edge: edge, outline: outline, cornerRadius: cornerRadius, window: window)
            }
        }
    }
}
