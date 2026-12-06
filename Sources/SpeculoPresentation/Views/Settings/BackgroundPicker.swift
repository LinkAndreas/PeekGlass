import SwiftUI
import SpeculoDomain

/// The background choices as a row of swatches (none, the gradients, a color and a picture),
/// centered, named underneath, like Accent color in System Settings.
/// Hovering a preset names it and reports it, so a preview can show it before it is chosen.
struct BackgroundPicker: View {
    @Binding var background: CaptureBackground
    /// What no background means here: transparent for captures, black for full screen.
    var none = BackgroundNone.transparent
    /// The color last picked here, offered again when Color is chosen once more.
    @Binding var lastColor: RGBA
    /// The background under the pointer, for previews.
    @Binding var hovered: CaptureBackground?

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
        HStack(spacing: 2) {
                BackgroundSwatch(title: none.title, isSelected: background == .none) {
                    background = .none
                } content: {
                    switch none {
                    case .transparent: Checkerboard(square: 4)
                    case .black: Color.black
                    }
                }
                .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.none))
                Divider().frame(height: 16).padding(.horizontal, 3)
                ForEach(BackgroundPreset.allCases) { preset in
                    BackgroundSwatch(title: preset.title, isSelected: background == .gradient(preset)) {
                        background = .gradient(preset)
                    } content: {
                        BackgroundFill(background: .gradient(preset))
                    }
                    .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.gradient(preset)))
                }
                Divider().frame(height: 16).padding(.horizontal, 3)
                BackgroundSwatch(title: "Color", isSelected: isColor, select: pickColor) {
                    CustomColorFill(color: chosenColor)
                }
                BackgroundSwatch(title: "Picture", isSelected: isImage) {
                    if !isImage, let url = ImagePanel.choose() { background = .image(url) }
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
    }

    private var chosenColor: RGBA? {
        if case .color(let rgba) = background { rgba } else { nil }
    }

    /// Chooses a color background and opens the Colors window to change it.
    private func pickColor() {
        let start = chosenColor ?? lastColor
        background = .color(start)
        let background = $background, lastColor = $lastColor
        ColorPanel.shared.edit(start) { color in
            // Only while a color is still the choice: picking a preset ends the editing.
            guard case .color = background.wrappedValue else { return }
            background.wrappedValue = .color(color)
            lastColor.wrappedValue = color
        }
    }

    private var isColor: Bool {
        if case .color = background { true } else { false }
    }

    private var isImage: Bool {
        if case .image = background { true } else { false }
    }
}
