import SwiftUI
import SpeculoDomain

/// The frame finishes as a row of swatches, like Accent color in System Settings: none, the
/// real devices' finishes, and a custom color, with the choice named underneath.
struct FramePicker: View {
    @Binding var frame: FrameStyle
    @Binding var customColor: RGBA

    var body: some View {
        VStack(alignment: .trailing, spacing: 4) {
            HStack(spacing: 4) {
                FrameSwatch(title: FrameStyle.none.title, isSelected: frame == .none) {
                    frame = .none
                } fill: {
                    NoFrameSymbol()
                }
                ForEach(FrameStyle.finishes) { finish in
                    FrameSwatch(title: finish.title, isSelected: frame == finish) {
                        frame = finish
                    } fill: {
                        (finish.color ?? .black).color
                    }
                }
                FrameSwatch(title: FrameStyle.custom.title, isSelected: frame == .custom) {
                    frame = .custom
                } fill: {
                    AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red], center: .center)
                }
            }
            FrameCaption(frame: frame, customColor: $customColor)
        }
    }
}
