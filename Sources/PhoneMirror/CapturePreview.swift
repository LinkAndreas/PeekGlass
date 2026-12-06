import AVFoundation
import SwiftUI

/// AVCaptureVideoPreviewLayer in a layer-hosting NSView, rounded via the layer because
/// SwiftUI clip shapes don't reliably clip AppKit-backed content.
struct CapturePreview: NSViewRepresentable {
    let session: AVCaptureSession
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> PreviewNSView { PreviewNSView(session: session) }

    func updateNSView(_ view: PreviewNSView, context: Context) {
        view.previewLayer.cornerRadius = cornerRadius
    }
}

final class PreviewNSView: NSView {
    let previewLayer: AVCaptureVideoPreviewLayer

    init(session: AVCaptureSession) {
        previewLayer = AVCaptureVideoPreviewLayer(session: session)
        super.init(frame: .zero)
        layer = CALayer()
        wantsLayer = true
        previewLayer.videoGravity = .resizeAspect
        previewLayer.backgroundColor = NSColor.black.cgColor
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
