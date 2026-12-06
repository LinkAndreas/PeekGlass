import AppKit
import SwiftUI

/// Hands the hosting NSWindow to a closure, outside of layout.
struct WindowAccessor: NSViewRepresentable {
    let onWindow: (NSWindow) -> Void

    func makeNSView(context: Context) -> WindowObservingView {
        WindowObservingView(onWindow: onWindow)
    }

    func updateNSView(_ view: WindowObservingView, context: Context) {}
}
