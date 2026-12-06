import SwiftUI
import SpeculoDomain

/// The frame styles side by side as small devices, like the appearance picker in System Settings.
struct FramePicker: View {
    @Binding var selection: FrameStyle

    var body: some View {
        HStack(spacing: 28) {
            ForEach(FrameStyle.allCases) { style in
                FrameOption(style: style, isSelected: selection == style) { selection = style }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }
}
