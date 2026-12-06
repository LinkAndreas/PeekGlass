import SwiftUI
import SpeculoDomain

/// The frame as a preview device next to a row of finishes, like the accent colors in
/// System Settings: none, the real devices' finishes, and a custom color.
struct FramePicker: View {
    @Binding var frame: FrameStyle
    @Binding var customColor: RGBA

    private var color: RGBA? { frame == .custom ? customColor : frame.color }

    var body: some View {
        HStack(spacing: 24) {
            FrameThumbnail(color: color, size: CGSize(width: 50, height: 100))
                .animation(.snappy, value: color)
            VStack(alignment: .leading, spacing: 10) {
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
        .padding(.vertical, 4)
    }
}
