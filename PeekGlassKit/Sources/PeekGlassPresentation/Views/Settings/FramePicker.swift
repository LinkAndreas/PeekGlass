import SwiftUI
import PeekGlassDomain

/// The frame finishes as a row of round swatches, like the accent colors in System Settings:
/// the real devices' finishes, then a color of one's own. Hovering a finish reports it, so a
/// preview can show it before it is chosen.
struct FramePicker: View {
    @Binding var frame: FrameStyle
    @Binding var customColor: RGBA
    /// The finish under the pointer, for previews.
    @Binding var hovered: FrameStyle?

    var body: some View {
        HStack(spacing: 4) {
            ForEach(FrameStyle.finishes) { finish in
                Swatch(title: finish.title, isSelected: frame == finish, ink: (finish.color ?? .black).checkInk) {
                    ColorPanel.shared.stopEditing()
                    frame = finish
                } fill: {
                    (finish.color ?? .black).color
                }
                .modifier(HoverReport(hovered: $hovered, value: finish))
            }
            Swatch(title: FrameStyle.custom.title, isSelected: frame == .custom, select: pickColor) {
                CustomColorFill(color: frame == .custom ? customColor : nil)
            }
            .modifier(HoverReport(hovered: $hovered, value: FrameStyle.custom))
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(L10n.Settings.finish)
    }

    /// Chooses the custom color and opens the Colors window to change it.
    private func pickColor() {
        frame = .custom
        let frame = $frame, customColor = $customColor
        ColorPanel.shared.edit(customColor.wrappedValue) { color in
            // Only while the custom color is still the choice.
            if frame.wrappedValue == .custom { customColor.wrappedValue = color }
        }
    }
}
