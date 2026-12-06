import AppKit

/// Reports the window it is placed in, once it is in one.
///
/// The report is deferred to the next run loop turn: the receiver changes the window's style
/// mask, which rebuilds the window's frame view, and doing that during AppKit's layout pass
/// frees views that layout is still using.
final class WindowObservingView: NSView {
    private let onWindow: (NSWindow) -> Void

    init(onWindow: @escaping (NSWindow) -> Void) {
        self.onWindow = onWindow
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        DispatchQueue.main.async { [onWindow] in onWindow(window) }
    }
}
