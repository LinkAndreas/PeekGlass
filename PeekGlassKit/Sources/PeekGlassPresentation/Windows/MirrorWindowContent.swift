import SwiftUI
import PeekGlassDomain

/// A window's content once its view model exists. Without a device it shows the setup steps
/// and adopts the next device that connects. Survives unplugging and resumes when the device
/// comes back.
struct MirrorWindowContent: View {
    @Binding var deviceID: String?
    /// Identifies this window while it waits for a device.
    let token: UUID
    let mirror: MirrorViewModel

    @Environment(DevicesViewModel.self) private var manager
    @Environment(AppSettings.self) private var settings
    @State private var window = WindowController()

    var body: some View {
        DeviceView(mirror: mirror, window: window, settings: settings)
            .ignoresSafeArea()
            .navigationTitle(mirror.device?.name ?? "PeekGlass")
            .frame(minWidth: 120, minHeight: 120)
            .background(WindowAccessor { attached in
                let isNew = window.attach(attached)
                if isNew, settings.prefs.keepNewWindowsOnTop, !window.isPinned { window.togglePin() }
                resize()
            })
            .focusedSceneValue(\.mirror, MirrorContext(session: mirror, window: window))
            .modifier(AutoOpenMirrors(adopt: deviceID == nil ? adopt : nil))
            .onChange(of: manager.devices, initial: true) { syncConnection() }
            .onChange(of: manager.access) { syncConnection() }
            .onChange(of: mirror.videoSize) { resize() }
            .onChange(of: settings.prefs.frame) { resize() }
            .onChange(of: settings.prefs.flipLandscape) { resize() }
            .onChange(of: settings.prefs.playAudio, initial: true) { _, enabled in
                mirror.setAudioPlayback(enabled)
            }
            .onDisappear {
                mirror.stop()
                manager.setWaiting(token, false)
                if let deviceID { manager.setMirroring(deviceID, false) }
            }
            .alert(mirror.errorTitle, isPresented: Binding(
                get: { mirror.errorMessage != nil },
                set: { if !$0 { mirror.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(mirror.errorMessage ?? "")
            }
    }

    /// Becomes the mirror of `device`: the window's value changes to it, so it is found like
    /// any other device's window.
    private func adopt(_ device: MirrorDevice) {
        manager.setWaiting(token, false)
        manager.setMirroring(device.id, true)
        deviceID = device.id
        syncConnection()
    }

    private func syncConnection() {
        guard let deviceID else { return }
        if let device = manager.device(withID: deviceID) {
            let needsStart = mirror.device == nil || mirror.state == .disconnected
            if needsStart, manager.isAuthorized {
                mirror.start(device)
                resize()
            }
        } else if mirror.device != nil, mirror.state != .disconnected {
            mirror.suspend()
        }
    }

    private func resize() {
        window.resize(layout: DeviceLayout(screenPixels: mirror.videoSize, flip: settings.prefs.flipLandscape),
                      prefs: settings.prefs)
    }
}
