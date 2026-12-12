import AppKit
import SwiftUI
import PeekGlassDomain

/// The window PeekGlass opens with when no device is mirrored yet: welcome, access, then
/// connecting. As soon as a device connects (and access is granted), the device gets its own
/// window, in its frame, and this one closes. Reopening the app from the Dock with no window
/// open brings it back, or goes straight to a device that's plugged in.
public struct WelcomeWindow: View {
    @Environment(DevicesViewModel.self) private var manager
    @Environment(\.openWindow) private var openWindow
    @Environment(\.dismissWindow) private var dismissWindow
    /// Holds the waiting role while this window is open, so device windows leave new devices
    /// to it.
    @State private var token = UUID()
    @State private var isConfigured = false

    public static let id = "welcome"
    public static var title: Text { Text(L10n.Onboarding.welcomeTitle) }

    public init() {}

    public var body: some View {
        OnboardingView()
            .ignoresSafeArea()
            .background(WindowAccessor(beforeShow: holdBack, onWindow: configure))
            .modifier(AutoOpenMirrors(adopt: handOff))
            .onAppear { manager.setWaiting(token, true) }
            .onDisappear { manager.setWaiting(token, false) }
    }

    /// Opens the device's window and steps aside.
    private func handOff(_ device: MirrorDevice) {
        openWindow(id: "mirror", value: device.id)
        dismissWindow(id: Self.id)
    }

    private func configure(_ window: NSWindow) {
        guard !isConfigured else { return }
        isConfigured = true
        window.isMovableByWindowBackground = true
        // The window keeps the size it opens at: the pages are laid out for it.
        window.styleMask.remove(.resizable)
        window.standardWindowButton(.zoomButton)?.isEnabled = false
    }

    /// Someone who has set PeekGlass up usually starts it with a device plugged in, and macOS
    /// takes a moment to report it: the window stays transparent until then, so it doesn't flash
    /// up only to close again. This runs before the window is first on screen; made transparent
    /// any later, it would show for a moment first.
    private func holdBack(_ window: NSWindow) {
        guard manager.isAuthorized else { return }
        window.alphaValue = 0
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1.5))
            await NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.25
                window.animator().alphaValue = 1
            }
        }
    }
}
