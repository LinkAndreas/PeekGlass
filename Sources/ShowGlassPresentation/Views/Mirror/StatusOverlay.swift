import SwiftUI
import ShowGlassDomain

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
            SetupScreen()
        case .connecting:
            StatusMessage(symbol: nil, title: "Unlock \(deviceName ?? "Your Device")",
                          detail: "If asked, tap Trust on the device.")
        case .asleep:
            StatusMessage(symbol: "lock.fill", title: "Screen Locked",
                          detail: "Unlock \(deviceName ?? "your device") to see its screen.", dimmed: true)
        case .disconnected:
            StatusMessage(symbol: "cable.connector.slash", title: "Disconnected",
                          detail: "Connect it with a cable to continue.")
        case .failed(let error):
            StatusMessage(symbol: "exclamationmark.triangle.fill", title: "Couldn’t Start Mirroring",
                          detail: error, retry: retry)
        }
    }
}
