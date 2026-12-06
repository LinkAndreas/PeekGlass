import SwiftUI
import PeekGlassDomain

/// The background choices as one form row, like Accent color in System Settings: none, a
/// custom color and a picture beside the title with the choice named underneath, then a strip
/// of solid colors and a strip of gradients. One row, so it reads as one setting.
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
        VStack(spacing: 10) {
            LabeledContent {
                VStack(alignment: .trailing, spacing: 4) {
                    HStack(spacing: 0) {
                        BackgroundSwatch(title: none.title, isSelected: background == .none) {
                            choose(.none)
                        } content: {
                            switch none {
                            case .transparent: Checkerboard(square: 4)
                            case .black: Color.black
                            }
                        }
                        .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.none))
                        BackgroundSwatch(title: L10n.Background.customColor, isSelected: customColor != nil, select: pickColor) {
                            CustomColorFill(color: customColor)
                        }
                        BackgroundSwatch(title: L10n.Background.picture, isSelected: isImage) {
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
            VStack(spacing: 4) {
                HStack {
                    Text(L10n.Background.solid)
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach(SolidPreset.allCases) { solid in
                            BackgroundSwatch(title: solid.title, isSelected: background == .color(solid.color)) {
                                choose(.color(solid.color))
                            } content: {
                                solid.color.color
                            }
                            .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.color(solid.color)))
                        }
                    }
                }
                HStack {
                    Text(L10n.Background.gradient)
                    Spacer()
                    HStack(spacing: 0) {
                        ForEach(BackgroundPreset.allCases) { preset in
                            BackgroundSwatch(title: preset.title, isSelected: background == .gradient(preset)) {
                                choose(.gradient(preset))
                            } content: {
                                BackgroundFill(background: .gradient(preset))
                            }
                            .modifier(HoverReport(hovered: $hovered, value: CaptureBackground.gradient(preset)))
                        }
                    }
                }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding(.bottom, 4)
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
