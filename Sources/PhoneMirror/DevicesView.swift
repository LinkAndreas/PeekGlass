import AppKit
import SwiftUI

/// Guided setup and device list.
struct DevicesView: View {
    @Environment(DeviceManager.self) private var manager
    @Environment(\.openWindow) private var openWindow
    @State private var showHint = false

    var body: some View {
        let hasDevice = !manager.devices.isEmpty

        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(systemName: "iphone.gen3.radiowaves.left.and.right")
                    .font(.system(size: 30, weight: .light))
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Phone Mirror").font(.title2.bold())
                    Text("Mirror your iPhone or iPad over USB.").foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 14) {
                SetupStep(number: 1, title: "Allow camera and microphone access",
                          detail: "macOS delivers the device's screen as a camera-type source and its sound as a microphone. Nothing is recorded from your Mac's own camera or microphone.",
                          done: manager.isAuthorized) {
                    if manager.authorization == .notDetermined {
                        Button("Allow…") { Task { await manager.requestAccess() } }
                            .keyboardShortcut(.defaultAction)
                    } else if !manager.isAuthorized {
                        Button("Open Privacy Settings") {
                            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!)
                        }
                    }
                }
                SetupStep(number: 2, title: "Connect with a cable",
                          detail: "Use a USB or Lightning cable that carries data, not just power.",
                          done: hasDevice) { EmptyView() }
                SetupStep(number: 3, title: "Unlock and tap “Trust”",
                          detail: "Enter your passcode on the device. It appears below a few seconds later.",
                          done: hasDevice) { EmptyView() }
            }

            Divider()

            if manager.isAuthorized && !hasDevice {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("Looking for devices…").foregroundStyle(.secondary)
                    }
                    if showHint {
                        Text("Still nothing? Unlock the device and check for the “Trust This Computer” prompt, then try another cable or USB port. A device that is locked or was never trusted does not show up.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .task {
                    showHint = false
                    try? await Task.sleep(for: .seconds(8))
                    if !Task.isCancelled { showHint = true }
                }
            }

            ForEach(manager.devices) { device in
                let isMirroring = manager.mirroring.contains(device.id)
                HStack {
                    Image(systemName: device.name.localizedCaseInsensitiveContains("iPad") ? "ipad" : "iphone")
                        .accessibilityHidden(true)
                    Text(device.name)
                    if isMirroring {
                        Text("Mirroring").font(.callout).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button(isMirroring ? "Show" : "Mirror") { openWindow(id: "mirror", value: device.id) }
                        .keyboardShortcut(manager.isAuthorized && manager.devices.count == 1 ? .defaultAction : nil)
                }
            }

            Divider()

            HStack {
                Button("Frame an Image…") { openWindow(id: "framer") }
                Spacer()
                SettingsLink { Text("Settings…") }
            }
        }
        .padding(24)
        .frame(width: 440)
        .autoOpenMirrors()
    }
}

private struct SetupStep<Action: View>: View {
    let number: Int
    let title: String
    let detail: String
    let done: Bool
    @ViewBuilder let action: () -> Action

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(done ? Color.green : Color.secondary.opacity(0.2))
                if done {
                    Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                        .accessibilityLabel("Done")
                } else {
                    Text("\(number)").font(.caption.bold())
                }
            }
            .frame(width: 22, height: 22)

            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                action()
            }
        }
    }
}
