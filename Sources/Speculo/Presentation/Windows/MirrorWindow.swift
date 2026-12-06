import SwiftUI

/// One window per device. Creates the window's session once, from the factory it was given.
struct MirrorWindow: View {
    let deviceID: String?
    let makeSession: @MainActor () -> MirrorViewModel

    @State private var mirror: MirrorViewModel?

    var body: some View {
        if let mirror {
            MirrorWindowContent(deviceID: deviceID, mirror: mirror)
        } else {
            Color.clear.onAppear { mirror = makeSession() }
        }
    }
}
