import SwiftUI
import PeekGlassDomain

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
            // Only before the window's device starts; setup is the welcome window's job.
            StatusBackground(dimmed: false)
        case .connecting:
            StatusMessage(symbol: nil, title: deviceName.map(L10n.Status.connectingTitle) ?? L10n.Status.connectingTitleGeneric,
                          detail: L10n.Status.connectingDetail)
        case .asleep:
            StatusMessage(symbol: "lock.fill", title: L10n.Status.lockedTitle,
                          detail: deviceName.map(L10n.Status.lockedDetail) ?? L10n.Status.lockedDetailGeneric, dimmed: true)
        case .disconnected:
            StatusMessage(symbol: "cable.connector.slash", title: L10n.Status.disconnectedTitle,
                          detail: L10n.Status.disconnectedDetail)
        case .failed(let error):
            StatusMessage(symbol: "exclamationmark.triangle.fill", title: L10n.Status.failedTitle,
                          detail: error, retry: retry)
        }
    }
}
