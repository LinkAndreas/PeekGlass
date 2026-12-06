import SwiftUI
import PeekGlassDomain

/// What a window without a device shows on its screen: the one next step, either allowing
/// access or connecting a device. The window turns into the mirror once a device connects.
struct SetupScreen: View {
    @Environment(DevicesViewModel.self) private var manager

    var body: some View {
        Group {
            if manager.isAuthorized {
                ConnectStep()
            } else {
                AccessStep()
            }
        }
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(StatusBackground(dimmed: false))
        .tint(Brand.accent)
        .environment(\.colorScheme, .dark)
        .animation(.smooth(duration: 0.35), value: manager.isAuthorized)
    }
}
