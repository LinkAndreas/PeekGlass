import AppKit
import SwiftUI
import SpeculoDomain

/// One calm screen that shows only the next thing to do.
public struct DevicesView: View {
    @Environment(DevicesViewModel.self) private var manager

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            if !manager.isAuthorized {
                AccessStep()
            } else if manager.devices.isEmpty {
                ConnectStep()
            } else {
                DeviceList()
            }
        }
        .padding(.horizontal, 36)
        .padding(.top, 44)
        .padding(.bottom, 32)
        .frame(width: 380)
        .background(BrandBackground())
        .tint(Brand.accent)
        .animation(.smooth(duration: 0.35), value: manager.isAuthorized)
        .animation(.smooth(duration: 0.35), value: manager.devices)
        .autoOpenMirrors()
    }
}
