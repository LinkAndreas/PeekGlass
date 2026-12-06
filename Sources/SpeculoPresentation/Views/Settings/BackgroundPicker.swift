import SwiftUI
import SpeculoDomain

/// The background choices as three form rows, like Accent color in System Settings:
/// - the main row: none, a custom color and a picture, with the choice named underneath;
/// - Solid: curated colors;
/// - Gradient: curated gradients.
/// Hovering a swatch names it and reports it, so a preview can show it before it is chosen.
struct BackgroundPicker: View {
    let title: String
    let description: String
    @Binding var background: CaptureBackground
    /// What no background means here: transparent for captures, black for full screen.
    var none = BackgroundNone.transparent
    /// The custom color last picked here, offered again when Custom Color is chosen once more.
    @Binding var lastColor: RGBA
    /// The background under the pointer, for previews.
    @Binding var hovered: CaptureBackground?

    var body: some View {
        LabeledContent {
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 2) {
                    BackgroundSwatch(title: none.title, isSelected: background == .none) {
                        choose(.none)
                    } content: {
                        switch none {
                        case .transparent: Checkerboard(square: 4)
                        case .black: Color.black
                        }
                    }
                    .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.none))
                    BackgroundSwatch(title: "Custom Color", isSelected: customColor != nil, select: pickColor) {
                        CustomColorFill(color: customColor)
                    }
                    BackgroundSwatch(title: "Picture", isSelected: isImage) {
                        if !isImage, let url = ImagePanel.choose() { choose(.image(url)) }
                    } content: {
                        ZStack {
                            Color(nsColor: .quaternaryLabelColor)
                            Image(systemName: "photo")
                                .font(.system(size: 9, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                BackgroundCaption(background: $background, hovered: hovered, none: none)
            }
        } label: {
            Text(title)
            Text(description)
        }
        LabeledContent("Solid") {
            SwatchGrid(items: SolidPreset.allCases) { solid in
                BackgroundSwatch(title: solid.title, isSelected: background == .color(solid.color)) {
                    choose(.color(solid.color))
                } content: {
                    solid.color.color
                }
                .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.color(solid.color)))
            }
        }
        LabeledContent("Gradient") {
            SwatchGrid(items: BackgroundPreset.allCases) { preset in
                BackgroundSwatch(title: preset.title, isSelected: background == .gradient(preset)) {
                    choose(.gradient(preset))
                } content: {
                    BackgroundFill(background: .gradient(preset))
                }
                .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.gradient(preset)))
            }
        }
    }

    /// A color that isn't one of the solids.
    private var customColor: RGBA? {
        if case .color(let rgba) = background, SolidPreset(rgba) == nil { rgba } else { nil }
    }

    private var isImage: Bool {
        if case .image = background { true } else { false }
    }

    /// Chooses a preset, ending any editing in the Colors window.
    private func choose(_ choice: CaptureBackground) {
        ColorPanel.shared.stopEditing()
        background = choice
    }

    /// Chooses a custom color and opens the Colors window to change it.
    private func pickColor() {
        let start = customColor ?? lastColor
        background = .color(start)
        let background = $background, lastColor = $lastColor
        ColorPanel.shared.edit(start) { color in
            background.wrappedValue = .color(color)
            lastColor.wrappedValue = color
        }
    }
}
