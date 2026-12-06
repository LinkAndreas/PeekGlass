import SwiftUI
import ShowGlassDomain

/// The fill of a "pick your own color" swatch: a color wheel until a color is chosen, then that
/// color inside a thin color-wheel ring, so it still reads as the custom choice.
struct CustomColorFill: View {
    let color: RGBA?

    private static let wheel = AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red],
                                               center: .center)

    var body: some View {
        if let color {
            ZStack {
                Self.wheel
                color.color.padding(2.5).clipShape(Circle())
            }
        } else {
            Self.wheel
        }
    }
}
