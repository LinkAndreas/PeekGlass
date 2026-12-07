import SwiftUI
import PeekGlassDomain

/// The canvas shapes as a row of tiles, each showing its shape.
struct AspectPicker: View {
    @Binding var aspect: CaptureAspect

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.Settings.aspectRatio)
            HStack(spacing: 6) {
                ForEach(CaptureAspect.allCases) { choice in
                    AspectTile(aspect: choice, selection: $aspect)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.Settings.aspectRatio)
    }
}
