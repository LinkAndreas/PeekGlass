import SwiftUI
import ShowGlassDomain

/// The frame finishes as a row of swatches, like Accent color in System Settings: none, the
/// real devices' finishes, and a custom color, with the choice named underneath. Hovering a finish names it
/// and reports it, so a preview can show it before it is chosen.
struct FramePicker: View {
    @Binding var frame: FrameStyle
    @Binding var customColor: RGBA
    /// The finish under the pointer, for previews.
    @Binding var hovered: FrameStyle?

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                FrameSwatch(title: FrameStyle.none.title, isSelected: frame == .none) {
                    frame = .none
                } fill: {
                    NoFrameSymbol()
                }
                .modifier(HoverReport(hovered: $hovered, value: FrameStyle.none))
                ForEach(FrameStyle.finishes) { finish in
                    FrameSwatch(title: finish.title, isSelected: frame == finish) {
                        frame = finish
                    } fill: {
                        (finish.color ?? .black).color
                    }
                    .modifier(HoverReport(hovered: $hovered, value: finish))
                }
                FrameSwatch(title: FrameStyle.custom.title, isSelected: frame == .custom, select: pickColor) {
                    CustomColorFill(color: frame == .custom ? customColor : nil)
                }
                .modifier(HoverReport(hovered: $hovered, value: FrameStyle.custom))
            }
            FrameCaption(frame: frame, hovered: hovered)
        }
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
