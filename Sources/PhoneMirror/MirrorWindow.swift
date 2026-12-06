import SwiftUI

/// One window per device. Survives unplugging and resumes when the device comes back.
struct MirrorWindow: View {
    let deviceID: String?

    @Environment(DeviceManager.self) private var manager
    @Environment(AppSettings.self) private var settings
    @State private var mirror = MirrorSession()
    @State private var window = WindowController()

    var body: some View {
        DeviceView(mirror: mirror, window: window, settings: settings)
            .ignoresSafeArea()
            .frame(minWidth: 120, minHeight: 120)
            .background(WindowAccessor { window.attach($0) })
            .focusedSceneValue(\.mirror, MirrorContext(session: mirror, window: window))
            .autoOpenMirrors()
            .onChange(of: manager.devices, initial: true) { syncConnection() }
            .onChange(of: manager.authorization) { syncConnection() }
            .onChange(of: mirror.videoSize) { resize() }
            .onChange(of: settings.prefs.showBezel) { resize() }
            .onChange(of: settings.prefs.sizing) { resize() }
            .onChange(of: settings.prefs.flipLandscape) { resize() }
            .onChange(of: settings.prefs.playAudio, initial: true) { _, enabled in
                mirror.setAudioPlayback(enabled)
            }
            .onAppear { if let deviceID { manager.setMirroring(deviceID, true) } }
            .onDisappear {
                mirror.stop()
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

    private func syncConnection() {
        guard let deviceID else { return }
        if let device = manager.device(withID: deviceID) {
            let needsStart = mirror.device == nil || mirror.state == .disconnected
            if needsStart, manager.isAuthorized, let capture = manager.captureDevice(for: device) {
                mirror.start(device, captureDevice: capture)
                window.setTitle(device.name)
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

struct MirrorContext {
    let session: MirrorSession
    let window: WindowController
}

private struct MirrorContextKey: FocusedValueKey {
    typealias Value = MirrorContext
}

extension FocusedValues {
    var mirror: MirrorContext? {
        get { self[MirrorContextKey.self] }
        set { self[MirrorContextKey.self] = newValue }
    }
}

/// Opens a mirror window whenever a device is newly connected (if enabled).
private struct AutoOpenMirrors: ViewModifier {
    @Environment(DeviceManager.self) private var manager
    @Environment(AppSettings.self) private var settings
    @Environment(\.openWindow) private var openWindow

    func body(content: Content) -> some View {
        content
            .onChange(of: manager.devices, initial: true) { openNewDevices() }
            .onChange(of: manager.authorization) { openNewDevices() }
    }

    private func openNewDevices() {
        guard settings.prefs.autoOpenDevices, manager.isAuthorized else { return }
        for device in manager.devices where manager.claimAutoOpen(device.id) {
            openWindow(id: "mirror", value: device.id)
        }
    }
}

extension View {
    func autoOpenMirrors() -> some View { modifier(AutoOpenMirrors()) }
}

/// Shared by the menu bar, the context menu and the hover controls.
struct MirrorMenuItems: View {
    let context: MirrorContext?
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        let session = context?.session
        let canCapture = session?.canCapture ?? false
        let isRecording = session?.isRecording ?? false

        Button("Save Screenshot") { session?.saveScreenshot(prefs: settings.prefs) }
            .keyboardShortcut("s")
            .disabled(!canCapture)

        Button("Copy Screenshot") { session?.copyScreenshot(prefs: settings.prefs) }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(!canCapture)

        Button(isRecording ? "Stop Recording" : "Start Recording") { session?.toggleRecording(prefs: settings.prefs) }
            .keyboardShortcut("r")
            .disabled(!canCapture && !isRecording)

        Divider()

        Toggle("Show Bezel", isOn: $settings.prefs.showBezel)
            .keyboardShortcut("b", modifiers: [.command, .shift])

        Picker("Bezel Color", selection: $settings.prefs.bezelColor) {
            ForEach(BezelPreset.all) { preset in
                Text(preset.name).tag(preset.color)
            }
        }

        Toggle("Play Audio", isOn: $settings.prefs.playAudio)
            .keyboardShortcut("m", modifiers: [.command, .shift])

        Toggle("Cutout on Right in Landscape", isOn: $settings.prefs.flipLandscape)

        Picker("Size", selection: $settings.prefs.sizing) {
            ForEach(SizingMode.allCases) { mode in
                Text(mode.title).tag(mode)
            }
        }

        Divider()

        Toggle("Keep on Top", isOn: Binding(
            get: { context?.window.isPinned ?? false },
            set: { _ in context?.window.togglePin() }
        ))
        .keyboardShortcut("t", modifiers: [.command, .option])
        .disabled(context == nil)

        Button(context?.window.isFullScreen == true ? "Exit Full Screen" : "Enter Full Screen") {
            context?.window.toggleFullScreen()
        }
        .keyboardShortcut("f", modifiers: [.command, .control])
        .disabled(context == nil)

        Button("Close Window") { context?.window.close() }
            .disabled(context == nil)
    }
}
