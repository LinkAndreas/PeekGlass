import SwiftUI
import SpeculoDomain

/// One side for the camera in landscape: a small sideways device with its camera there,
/// ringed when chosen.
struct LandscapeCameraOption: View {
    let title: String
    let cameraOnRight: Bool
    let frameColor: RGBA?
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            VStack(spacing: 6) {
                FrameThumbnail(color: frameColor ?? RGBA(hex: 0x2E2E30), size: CGSize(width: 26, height: 52))
                    .rotationEffect(.degrees(cameraOnRight ? 90 : -90))
                    .frame(width: 52, height: 26)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
                    }
                Text(title)
                    .font(.caption)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Camera on the \(title.lowercased())")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
