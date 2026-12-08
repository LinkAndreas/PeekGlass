import SwiftUI
import PeekGlassDomain

/// A device's window: the device in its frame, and nothing else. Creates the window's view
/// model once, from the factory it was given. A window for a device that already has one, or
/// one without a device, closes itself: setup happens in the welcome window.
public struct MirrorWindow: View {
    @Binding var deviceID: String?
    let makeSession: @MainActor () -> MirrorViewModel

    @State private var mirror: MirrorViewModel?
    @State private var isRedundant = false
    @Environment(DevicesViewModel.self) private var manager

    public init(deviceID: Binding<String?>, makeSession: @escaping @MainActor () -> MirrorViewModel) {
        _deviceID = deviceID
        self.makeSession = makeSession
    }

    /// Claims the device before the content appears, so a second window opened at the same
    /// moment sees the claim and closes.
    private func open() {
        guard let deviceID, !manager.mirroring.contains(deviceID) else { return close() }
        manager.setMirroring(deviceID, true)
        mirror = makeSession()
    }

    private func close() {
        isRedundant = true
    }

    public var body: some View {
        if let mirror {
            MirrorWindowContent(deviceID: $deviceID, mirror: mirror)
        } else if isRedundant {
            // SwiftUI's dismiss action doesn't close a window during launch, so close it directly.
            Color.clear.background(WindowAccessor { $0.close() })
        } else {
            Color.clear.onAppear(perform: open)
        }
    }
}
