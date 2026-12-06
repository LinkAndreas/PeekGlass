import SwiftUI

/// Close, minimize and full screen, in the order of the macOS window buttons, grouped in
/// one capsule that matches the controls at the bottom.
struct WindowButtons: View {
    let window: WindowController

    var body: some View {
        HStack(spacing: 0) {
            HoverButton(symbol: "xmark", label: "Close", help: "Close  ⌘W") {
                window.close()
            }
            HoverButton(symbol: "minus", label: "Minimize", help: "Minimize  ⌘M",
                        unavailableHelp: "Exit full screen to minimize") {
                window.minimize()
            }
            .disabled(window.isFullScreen)
            HoverButton(symbol: window.isFullScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                        label: window.isFullScreen ? "Exit Full Screen" : "Enter Full Screen",
                        help: "Full Screen  ⌃⌘F") {
                window.toggleFullScreen()
            }
        }
        .modifier(ControlCapsule())
    }
}
