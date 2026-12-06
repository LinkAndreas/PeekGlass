import SwiftUI
import SpeculoDomain

/// Close and full screen in the screen's top corner, like Picture in Picture.
struct WindowButtons: View {
    let window: WindowController

    var body: some View {
        HStack(spacing: 6) {
            HoverButton(symbol: "xmark", label: "Close", help: "Close  ⌘W", size: 24) {
                window.close()
            }
            .background(Circle().fill(.black.opacity(0.55)))

            HoverButton(symbol: window.isFullScreen ? "arrow.down.right.and.arrow.up.left" : "arrow.up.left.and.arrow.down.right",
                        label: window.isFullScreen ? "Exit Full Screen" : "Enter Full Screen",
                        help: "Full Screen  ⌃⌘F", size: 24) {
                window.toggleFullScreen()
            }
            .background(Circle().fill(.black.opacity(0.55)))
        }
    }
}
