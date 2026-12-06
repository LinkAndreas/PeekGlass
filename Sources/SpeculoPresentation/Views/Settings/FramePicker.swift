import SwiftUI
import SpeculoDomain

/// The frame as a preview device above a row of finishes, like the accent colors in System
/// Settings: none, the real devices' finishes, and a custom color. The choice is named below.
struct FramePicker: View {
    @Binding var frame: FrameStyle
    @Binding var customColor: RGBA

    private var color: RGBA? { frame == .custom ? customColor : frame.color }

    var body: some View {
        VStack(spacing: 14) {
            FrameThumbnail(color: color, size: CGSize(width: 60, height: 120))
                .shadow(color: .black.opacity(0.18), radius: 6, y: 2)
                .animation(.snappy, value: color)
            HStack(spacing: 8) {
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
            HStack(spacing: 8) {
                Text(frame.title)
                    .foregroundStyle(.secondary)
                if frame == .custom {
                    ColorPicker("Frame color", selection: Binding(
                        get: { customColor.color },
                        set: { customColor = RGBA($0) }
                    ), supportsOpacity: false)
                    .labelsHidden()
                }
            }
            .frame(height: 22)
        }
    }
}
