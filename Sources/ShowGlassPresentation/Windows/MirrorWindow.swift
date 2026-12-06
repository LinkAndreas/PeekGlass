import SwiftUI
import ShowGlassDomain

/// The app's only kind of window: one per device, or one waiting for a device, which shows
/// the setup steps and becomes that device's mirror when it connects. Creates the window's
/// view model once, from the factory it was given. A window for a device that already has
/// one, or a second waiting window, closes itself.
public struct MirrorWindow: View {
    @Binding var deviceID: String?
    let makeSession: @MainActor () -> MirrorViewModel

    @State private var mirror: MirrorViewModel?
    @State private var isRedundant = false
    @State private var token = UUID()
    @Environment(DevicesViewModel.self) private var manager

    public init(deviceID: Binding<String?>, makeSession: @escaping @MainActor () -> MirrorViewModel) {
        _deviceID = deviceID
        self.makeSession = makeSession
    }

    /// Claims the device (or the waiting role) before the content appears, so a second window
    /// opened at the same moment sees the claim and closes.
    private func open() {
        if let deviceID {
            guard !manager.mirroring.contains(deviceID) else { return close() }
            manager.setMirroring(deviceID, true)
        } else {
            guard manager.waitingWindows.isEmpty else { return close() }
            manager.setWaiting(token, true)
        }
        mirror = makeSession()
    }

    private func close() {
        isRedundant = true
    }

    public var body: some View {
        if let mirror {
            MirrorWindowContent(deviceID: $deviceID, token: token, mirror: mirror)
        } else if isRedundant {
            // SwiftUI's dismiss action doesn't close a window during launch, so close it directly.
            Color.clear.background(WindowAccessor { $0.close() })
        } else {
            Color.clear.onAppear(perform: open)
        }
    }
}
