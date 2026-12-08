import SwiftUI
import PeekGlassDomain

/// A device window's content once its view model exists. Survives unplugging and resumes when
/// the device comes back.
struct MirrorWindowContent: View {
    @Binding var deviceID: String?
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
            .modifier(AutoOpenMirrors(adopt: nil))
            .onChange(of: manager.devices, initial: true) { syncConnection() }
            .onChange(of: manager.access) { syncConnection() }
            .onChange(of: mirror.videoSize) { resize() }
            .onChange(of: settings.prefs.frame) { resize() }
            .onChange(of: settings.prefs.flipLandscape) { resize() }
            .onChange(of: settings.prefs.playAudio, initial: true) { _, enabled in
                mirror.setAudioPlayback(enabled)
                guard enabled else { return }
                Task { if await manager.requestSoundAccessIfNeeded() { mirror.reloadForSound() } }
            }
            .onDisappear {
                mirror.stop()
                if let deviceID { manager.setMirroring(deviceID, false) }
            }
            .alert(mirror.errorTitle, isPresented: Binding(
                get: { mirror.errorMessage != nil },
                set: { if !$0 { mirror.errorMessage = nil } }
            )) {
            } message: {
                Text(mirror.errorMessage ?? "")
            }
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
