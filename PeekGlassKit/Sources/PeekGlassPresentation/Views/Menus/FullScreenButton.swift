import SwiftUI

/// Enters or leaves full screen for the focused window. Replaces the system item, which
/// doesn't know the window has to gain a title bar first.
struct FullScreenButton: View {
    let context: MirrorContext?

    var body: some View {
        Button(context?.window.isFullScreen == true ? L10n.Menu.exitFullScreen : L10n.Menu.enterFullScreen) {
            context?.window.toggleFullScreen()
        }
        .keyboardShortcut("f", modifiers: [.command, .control])
        .disabled(context == nil)
    }
}
