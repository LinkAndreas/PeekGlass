import SwiftUI
import PeekGlassDomain

/// Which side the camera cutout is on in landscape, chosen from two pictures of the turned
/// device rather than from the words Left and Right.
struct CameraSidePicker: View {
    @Binding var cameraOnRight: Bool
    let frameColor: RGBA?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SettingsRowHeader(title: L10n.Settings.cameraSide, detail: L10n.Settings.cameraSideFooter)
            HStack(spacing: 10) {
                CameraSideTile(title: L10n.Settings.left, onRight: false, cameraOnRight: $cameraOnRight,
                               frameColor: frameColor)
                CameraSideTile(title: L10n.Settings.right, onRight: true, cameraOnRight: $cameraOnRight,
                               frameColor: frameColor)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.Settings.cameraSide)
    }
}
