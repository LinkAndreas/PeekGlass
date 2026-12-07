import SwiftUI

/// One color choice: a 24 pt circle or rounded square. Chosen, it gets a ring with a gap and a
/// check mark, so the choice never depends on telling colors apart. It grows a little under the
/// pointer and sinks when pressed.
struct Swatch<Fill: View>: View {
    enum Shape {
        case circle, square
    }

    let title: String
    let isSelected: Bool
    var shape = Shape.circle
    /// The check mark's color, so it reads on light and dark fills.
    var ink = Color.white
    let select: () -> Void
    @ViewBuilder let fill: () -> Fill

    var body: some View {
        Button(action: select) {
            fill()
                .frame(width: 24, height: 24)
                .clipShape(outline)
                .overlay { outline.strokeBorder(.primary.opacity(0.15), lineWidth: 0.5) }
                .overlay {
                    if isSelected { SwatchCheckmark(ink: ink) }
                }
                .padding(3)
                .overlay {
                    ring.strokeBorder(isSelected ? Color.accentColor : .clear, lineWidth: 2)
                }
                .contentShape(ring)
        }
        .buttonStyle(SwatchButtonStyle())
        .help(title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.snappy(duration: 0.2), value: isSelected)
    }

    /// A circle is a rounded square with half its width as the radius.
    private var outline: RoundedRectangle {
        shape == .circle ? RoundedRectangle(cornerRadius: 12, style: .circular)
                         : RoundedRectangle(cornerRadius: 6, style: .continuous)
    }

    /// The selection ring, 3 pt outside the fill.
    private var ring: RoundedRectangle {
        shape == .circle ? RoundedRectangle(cornerRadius: 15, style: .circular)
                         : RoundedRectangle(cornerRadius: 9, style: .continuous)
    }
}
