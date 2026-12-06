import SwiftUI
import SpeculoDomain

/// One window per device. Creates the window's session once, from the factory it was given.
/// A window restored for a device that already has one, or for no device, closes itself.
public struct MirrorWindow: View {
    let deviceID: String?
    let makeSession: @MainActor () -> MirrorViewModel

    @State private var mirror: MirrorViewModel?
    @State private var isRedundant = false
    @Environment(DevicesViewModel.self) private var manager

    public init(deviceID: String?, makeSession: @escaping @MainActor () -> MirrorViewModel) {
        self.deviceID = deviceID
        self.makeSession = makeSession
    }

    private func open() {
        guard let deviceID, !manager.mirroring.contains(deviceID) else {
            isRedundant = true
            return
        }
        // Claimed before the window's content appears, so a second window for the same
        // device (auto-opened while this one was being restored) sees it and closes.
        manager.setMirroring(deviceID, true)
        mirror = makeSession()
    }

    public var body: some View {
        if let mirror {
            MirrorWindowContent(deviceID: deviceID, mirror: mirror)
        } else if isRedundant {
            // SwiftUI's dismiss action doesn't close a window during launch, so close it directly.
            Color.clear.background(WindowAccessor { $0.close() })
        } else {
            Color.clear.onAppear(perform: open)
        }
    }
}
