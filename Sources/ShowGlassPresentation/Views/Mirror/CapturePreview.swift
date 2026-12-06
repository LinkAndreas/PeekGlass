import AppKit
import SwiftUI
import ShowGlassDomain

/// The live picture, rounded via the layer because SwiftUI clip shapes don't reliably clip
/// AppKit-backed content. It shows whatever layer its source provides.
struct CapturePreview: NSViewRepresentable {
    let source: CapturePreviewSource
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> PreviewNSView {
        PreviewNSView(previewLayer: source.makePreviewLayer())
    }

    func updateNSView(_ view: PreviewNSView, context: Context) {
        view.previewLayer.cornerRadius = cornerRadius
    }
}
