import SwiftUI
import ShowGlassDomain
import ShowGlassShared

/// The device body around the screen: outer shape, polished edge and home button.
struct BezelLayer: View {
    let geometry: DeviceGeometry
    let color: RGBA
    let shadow: DeviceShadow

    var body: some View {
        ZStack(alignment: .topLeading) {
            Path(geometry.outerPath)
                .fill(color.color)
                .shadow(color: .black.opacity(shadow.opacity), radius: shadow.radius, y: shadow.offset)
            Path(geometry.edgePath).stroke(color.edge.color, lineWidth: geometry.edgeWidth)
            if let button = geometry.homeButton {
                Circle()
                    .fill(color.shade.color)
                    .overlay(Circle().stroke(color.edge.color, lineWidth: max(1, geometry.edgeWidth * 0.6)))
                    .frame(width: button.width, height: button.height)
                    .position(x: button.midX, y: button.midY)
            }
        }
        // One flattened layer: the large shadow is rendered once, not on every frame.
        .drawingGroup()
    }
}
