import AppKit
import PeekGlassDomain

/// Hosts the preview layer and stays out of the way of SwiftUI's mouse handling.
final class PreviewNSView: NSView {
    let previewLayer: CALayer

    init(previewLayer: CALayer) {
        self.previewLayer = previewLayer
        super.init(frame: .zero)
        layer = CALayer()
        wantsLayer = true
        previewLayer.masksToBounds = true
        previewLayer.cornerCurve = .continuous
        layer?.addSublayer(previewLayer)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    /// Transparent to the mouse: dragging, hover and the context menu are handled by SwiftUI.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }
    override var mouseDownCanMoveWindow: Bool { true }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewLayer.frame = bounds
        CATransaction.commit()
    }
}
