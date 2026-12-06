import SwiftUI
import SpeculoDomain

/// Which side the camera is on when the device is turned, shown as two sideways devices to
/// pick from: iOS doesn't report it, so the frame can't know.
struct LandscapeCameraPicker: View {
    @Binding var cameraOnRight: Bool
    /// The frame's color, or `nil` without a frame.
    let frameColor: RGBA?

    var body: some View {
        HStack(spacing: 10) {
            LandscapeCameraOption(title: "Left", cameraOnRight: false, frameColor: frameColor,
                                  isSelected: !cameraOnRight) { cameraOnRight = false }
            LandscapeCameraOption(title: "Right", cameraOnRight: true, frameColor: frameColor,
                                  isSelected: cameraOnRight) { cameraOnRight = true }
        }
    }
}
