import SwiftUI
import SpeculoDomain

/// One window per device. Creates the window's session once, from the factory it was given.
public struct MirrorWindow: View {
    let deviceID: String?
    let makeSession: @MainActor () -> MirrorViewModel

    @State private var mirror: MirrorViewModel?

    public init(deviceID: String?, makeSession: @escaping @MainActor () -> MirrorViewModel) {
        self.deviceID = deviceID
        self.makeSession = makeSession
    }

    public var body: some View {
        if let mirror {
            MirrorWindowContent(deviceID: deviceID, mirror: mirror)
        } else {
            Color.clear.onAppear { mirror = makeSession() }
        }
    }
}
