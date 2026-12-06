import SwiftUI
import SpeculoDomain

/// The background choices as a row of swatches (none, the gradients, a color and a picture),
/// centered, named underneath, like Accent color in System Settings.
/// Hovering a preset names it and reports it, so a preview can show it before it is chosen.
struct BackgroundPicker: View {
    @Binding var background: CaptureBackground
    /// What no background means here: transparent for captures, black for full screen.
    var none = BackgroundNone.transparent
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
                BackgroundSwatch(title: "Color", isSelected: isColor) {
                    if !isColor { background = .color(RGBA(hex: 0x1C1C1E)) }
                } content: {
                    AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red], center: .center)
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

    private var isColor: Bool {
        if case .color = background { true } else { false }
    }

    private var isImage: Bool {
        if case .image = background { true } else { false }
    }
}
