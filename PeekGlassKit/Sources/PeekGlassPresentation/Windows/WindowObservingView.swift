import AppKit

/// Reports the window it is placed in, once it is in one.
///
/// The report is deferred to the next run loop turn: the receiver changes the window's style
/// mask, which rebuilds the window's frame view, and doing that during AppKit's layout pass
/// frees views that layout is still using. `beforeShow` is the exception: it runs at once, the
/// first time, before the window is on screen, for changes that must be in place by then and
/// leave the window's views alone (such as its transparency).
final class WindowObservingView: NSView {
    private let onWindow: (NSWindow) -> Void
    private var beforeShow: ((NSWindow) -> Void)?

    init(beforeShow: ((NSWindow) -> Void)? = nil, onWindow: @escaping (NSWindow) -> Void) {
        self.beforeShow = beforeShow
        self.onWindow = onWindow
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        if let beforeShow {
            self.beforeShow = nil
            beforeShow(window)
        }
        DispatchQueue.main.async { [onWindow] in onWindow(window) }
    }
}
