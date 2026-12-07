import SwiftUI
import PeekGlassDomain

/// The gradients, light and warm first, then cool and dark.
struct GradientSwatchGrid: View {
    @Binding var background: CaptureBackground
    @Binding var hovered: CaptureBackground?

    var body: some View {
        SwatchGrid {
            ForEach(BackgroundPreset.allCases) { preset in
                Swatch(title: preset.title, isSelected: background == .gradient(preset), shape: .square,
                       ink: preset.colors[0].checkInk) {
                    background = .gradient(preset)
                } fill: {
                    BackgroundFill(background: .gradient(preset))
                }
                .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.gradient(preset)))
            }
        }
    }
}
