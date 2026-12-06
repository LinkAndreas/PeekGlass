import SwiftUI

/// Close, minimize and full screen, in the order of the macOS window buttons, grouped in
/// one capsule that matches the controls at the bottom.
struct WindowButtons: View {
    let window: WindowController

    var body: some View {
        HStack(spacing: 0) {
            HoverButton(symbol: "xmark", label: L10n.Controls.close, help: "\(L10n.Controls.close)  ⌘W") {
                window.close()
            }
            HoverButton(symbol: "minus", label: L10n.Menu.minimize, help: "\(L10n.Menu.minimize)  ⌘M",
                        unavailableHelp: L10n.Controls.minimizeUnavailable) {
                window.minimize()
            }
            .disabled(window.isFullScreen)
            HoverButton(symbol: window.isFullScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                        label: window.isFullScreen ? L10n.Menu.exitFullScreen : L10n.Menu.enterFullScreen,
                        help: "\(L10n.Controls.fullScreen)  ⌃⌘F") {
                window.toggleFullScreen()
            }
        }
        .modifier(ControlCapsule())
    }
}
