import SwiftUI
import SpeculoDomain

/// The background choices as a row of swatches (none, the gradients, a color and a picture),
/// with the current choice named below, next to its color well or picture.
struct BackgroundPicker: View {
    @Binding var background: CaptureBackground
    /// What no background means here: transparent for captures, black for full screen.
    var none = BackgroundNone.transparent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                BackgroundSwatch(title: none.title, isSelected: background == .none) {
                    background = .none
                } content: {
                    switch none {
                    case .transparent: Checkerboard(square: 5)
                    case .black: Color.black
                    }
                }
                Divider().frame(height: 20)
                ForEach(BackgroundPreset.allCases) { preset in
                    BackgroundSwatch(title: preset.title, isSelected: background == .gradient(preset)) {
                        background = .gradient(preset)
                    } content: {
                        BackgroundFill(background: .gradient(preset))
                    }
                }
                Divider().frame(height: 20)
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
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            BackgroundCaption(background: $background, none: none)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var isColor: Bool {
        if case .color = background { true } else { false }
    }

    private var isImage: Bool {
        if case .image = background { true } else { false }
    }
}
