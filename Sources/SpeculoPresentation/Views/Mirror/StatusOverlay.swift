import SwiftUI
import SpeculoDomain

/// Shown on the screen whenever there's no live picture.
struct StatusOverlay: View {
    let state: MirrorState
    let deviceName: String?
    let retry: () -> Void

    var body: some View {
        switch state {
        case .live:
            Color.clear.allowsHitTesting(false)
        case .idle:
            StatusMessage(symbol: "cable.connector", title: "Waiting for Device",
                          detail: "Connect it with a cable.")
        case .connecting:
            StatusMessage(symbol: nil, title: "Unlock \(deviceName ?? "Your Device")",
                          detail: "Tap Trust if asked.")
        case .asleep:
            StatusMessage(symbol: "lock.fill", title: "Screen Locked", detail: nil, dimmed: true)
        case .disconnected:
            StatusMessage(symbol: "cable.connector.slash", title: "Disconnected",
                          detail: "Reconnect to continue.")
        case .failed(let error):
            StatusMessage(symbol: "exclamationmark.triangle.fill", title: "Couldn’t Start Mirroring",
                          detail: error, retry: retry)
        }
    }
}
