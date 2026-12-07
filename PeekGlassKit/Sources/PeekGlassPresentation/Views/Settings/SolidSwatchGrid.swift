import SwiftUI
import PeekGlassDomain

/// The solid colors, then a color of one's own, which opens the Colors window.
struct SolidSwatchGrid: View {
    @Binding var background: CaptureBackground
    @Binding var lastColor: RGBA
    @Binding var hovered: CaptureBackground?

    var body: some View {
        SwatchGrid {
            ForEach(SolidPreset.allCases) { solid in
                Swatch(title: solid.title, isSelected: background == .color(solid.color), shape: .square,
                       ink: solid.color.checkInk) {
                    ColorPanel.shared.stopEditing()
                    background = .color(solid.color)
                } fill: {
                    solid.color.color
                }
                .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.color(solid.color)))
            }
            Swatch(title: L10n.Background.customColor, isSelected: customColor != nil, shape: .square, select: pickColor) {
                CustomColorFill(color: customColor)
            }
        }
    }

    /// A color that isn't one of the solids.
    private var customColor: RGBA? {
        if case .color(let rgba) = background, SolidPreset(rgba) == nil { rgba } else { nil }
    }

    /// Chooses a custom color and opens the Colors window to change it.
    private func pickColor() {
        let start = customColor ?? lastColor
        background = .color(start)
        let background = $background
        ColorPanel.shared.edit(start) { color in
            background.wrappedValue = .color(color)
        }
    }
}
