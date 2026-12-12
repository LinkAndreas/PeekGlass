import AppKit
import SwiftUI

/// Hands the hosting NSWindow to a closure, outside of layout. `beforeShow` gets it once, at
/// once, before it is on screen (see ``WindowObservingView``).
struct WindowAccessor: NSViewRepresentable {
    var beforeShow: ((NSWindow) -> Void)?
    let onWindow: (NSWindow) -> Void

    func makeNSView(context: Context) -> WindowObservingView {
        WindowObservingView(beforeShow: beforeShow, onWindow: onWindow)
    }

    func updateNSView(_ view: WindowObservingView, context: Context) {}
}
