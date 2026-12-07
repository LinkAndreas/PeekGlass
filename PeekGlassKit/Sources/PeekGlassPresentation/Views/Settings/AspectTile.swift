import SwiftUI
import PeekGlassDomain

/// One canvas shape: its outline and a short name such as “16:9”; the full name is in the tooltip.
struct AspectTile: View {
    let aspect: CaptureAspect
    @Binding var selection: CaptureAspect

    var body: some View {
        let isSelected = selection == aspect
        Button {
            selection = aspect
        } label: {
            VStack(spacing: 5) {
                AspectGlyph(aspect: aspect)
                Text(aspect.shortTitle)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .buttonStyle(ChoiceTileStyle(isSelected: isSelected, height: 58))
        .help(aspect.title)
        .accessibilityLabel(aspect.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
