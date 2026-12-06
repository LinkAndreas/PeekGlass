import SwiftUI

struct DeviceRow: View {
    let device: MirrorDevice
    let isMirroring: Bool

    @Environment(\.openWindow) private var openWindow

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: device.name.localizedCaseInsensitiveContains("iPad") ? "ipad" : "iphone")
                .font(.title3)
                .foregroundStyle(.secondary)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(device.name)
                .lineLimit(1)
            Spacer(minLength: 8)
            Button(isMirroring ? "Show" : "Mirror") {
                openWindow(id: "mirror", value: device.id)
            }
            .controlSize(.regular)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.quaternary.opacity(0.6), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
