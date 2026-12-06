import SwiftUI

/// An icon button for the controls drawn over the device screen. Its tooltip names the
/// action and its shortcut, or, while it's unavailable, why.
struct HoverButton: View {
    let symbol: String
    let label: String
    let help: String
    var unavailableHelp: String?
    var tint: Color = .white
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
        }
        .buttonStyle(OverlayButtonStyle(tint: tint))
        .help(isEnabled ? help : (unavailableHelp ?? help))
        .accessibilityLabel(label)
    }
}
