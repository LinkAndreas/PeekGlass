import SwiftUI
import PeekGlassDomain

/// One side for the camera cutout: the turned device with the cutout there, and its name.
struct CameraSideTile: View {
    let title: String
    let onRight: Bool
    @Binding var cameraOnRight: Bool
    let frameColor: RGBA?

    var body: some View {
        let isSelected = cameraOnRight == onRight
        Button {
            cameraOnRight = onRight
        } label: {
            VStack(spacing: 6) {
                LandscapeThumbnail(frameColor: frameColor, cameraOnRight: onRight)
                Text(title)
            }
        }
        .buttonStyle(ChoiceTileStyle(isSelected: isSelected, height: 72))
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
