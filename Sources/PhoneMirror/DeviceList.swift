import SwiftUI

/// Connected devices. Mirror windows open on their own; this brings one back if it was closed.
struct DeviceList: View {
    @Environment(DeviceManager.self) private var manager

    var body: some View {
        VStack(spacing: 24) {
            StepHeader(symbol: "iphone.gen3",
                       title: manager.devices.count == 1 ? "Connected" : "\(manager.devices.count) Devices",
                       message: "Hover over the mirror for controls. Right-click for more.")

            VStack(spacing: 8) {
                ForEach(manager.devices) { device in
                    DeviceRow(device: device, isMirroring: manager.mirroring.contains(device.id))
                }
            }
        }
        .transition(.opacity)
    }
}
