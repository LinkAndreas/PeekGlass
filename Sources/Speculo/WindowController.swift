import AppKit
import Observation
import SwiftUI

/// Turns a SwiftUI window into a frameless, draggable, aspect-locked device window.
@MainActor @Observable
final class WindowController {
    private(set) var isPinned = false
    private(set) var isFullScreen = false

    @ObservationIgnored private weak var window: NSWindow?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var keyMonitor: Any?
    /// The device's real-world size at the last resize, to keep its scale when the display changes.
    @ObservationIgnored private var lastPhysical: CGSize?
    @ObservationIgnored private var lastProfile: DeviceProfile?

    /// Transparent margin around the device, relative to its short side, where the
    /// window draws its own soft shadow.
    static let shadowRatio: CGFloat = 0.06

    /// Window content size for a device of `content` size, including the shadow margin.
    static func windowSize(for content: CGSize) -> CGSize {
        let margin = shadowRatio * min(content.width, content.height)
        return CGSize(width: content.width + 2 * margin, height: content.height + 2 * margin)
    }

    /// Margin in points for a window of `size`.
    static func shadowMargin(in size: CGSize) -> CGFloat {
        min(size.width, size.height) * shadowRatio / (1 + 2 * shadowRatio)
    }

    func attach(_ window: NSWindow) {
        guard self.window !== window else { return }
        self.window = window
        // Borderless: a titled window draws a hairline border and a hard-edged system
        // shadow around transparent content. `.resizable` keeps it able to become key.
        window.styleMask = [.borderless, .closable, .resizable, .miniaturizable, .fullSizeContentView]
        installKeyMonitor()
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        // A borderless window hosting SwiftUI content doesn't move by its background;
        // dragging is started explicitly from a SwiftUI gesture (see `beginDrag`).
        window.isMovableByWindowBackground = false
        window.tabbingMode = .disallowed
        window.collectionBehavior.insert(.fullScreenPrimary)
        window.contentView?.wantsLayer = true
        window.contentView?.layer?.backgroundColor = NSColor.clear.cgColor

        observers.forEach(NotificationCenter.default.removeObserver)
        observers = [
            NSWindow.willEnterFullScreenNotification: true,
            NSWindow.didExitFullScreenNotification: false
        ].map { name, entering in
            NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, let window = self.window else { return }
                    self.isFullScreen = entering
                    window.backgroundColor = entering ? .black : .clear
                    if !entering {
                        window.styleMask.remove(.titled)
                    }
                }
            }
        }
    }

    /// Hands the mouse drag in progress to the window server, which then moves the window.
    func beginDrag() {
        guard let window, !isFullScreen, let event = NSApp.currentEvent,
              event.type == .leftMouseDragged || event.type == .leftMouseDown,
              event.window === window else { return }
        window.performDrag(with: event)
    }

    func setTitle(_ title: String) {
        window?.title = title
    }

    /// Locks the aspect ratio and keeps the device at the same real-world scale, so rotating
    /// it rotates the window, and unfolding an iPhone Duo grows the window like the device.
    func resize(layout: DeviceLayout, prefs: Preferences) {
        guard let window, !isFullScreen else { return }
        let device = layout.contentSize(bezel: prefs.showBezel)
        guard device.width > 0, device.height > 0 else { return }
        let content = Self.windowSize(for: device)
        window.contentAspectRatio = content

        let physical = Self.windowSize(for: layout.physicalSize(bezel: prefs.showBezel))
        let target: CGSize
        // Same device, rotated or folded: keep its scale. A different device (or the first
        // picture replacing the placeholder size) keeps the window's long edge instead.
        let sameDevice = lastProfile == layout.profile || (lastProfile?.isFoldable == true && layout.profile.isFoldable)
        if sameDevice, let lastPhysical, lastPhysical.width > 0 {
            let pointsPerInch = window.frame.width / lastPhysical.width
            target = CGSize(width: physical.width * pointsPerInch, height: physical.height * pointsPerInch)
        } else {
            let longEdge = max(window.frame.width, window.frame.height)
            target = content.width >= content.height
                ? CGSize(width: longEdge, height: longEdge * content.height / content.width)
                : CGSize(width: longEdge * content.width / content.height, height: longEdge)
        }
        let fitted = clampToScreen(target, window: window)
        lastPhysical = CGSize(width: physical.width * fitted.width / target.width,
                              height: physical.height * fitted.height / target.height)
        lastProfile = layout.profile
        setSize(fitted, of: window)
    }

    func togglePin() {
        isPinned.toggle()
        window?.level = isPinned ? .floating : .normal
        if isPinned {
            window?.collectionBehavior.insert(.canJoinAllSpaces)
        } else {
            window?.collectionBehavior.remove(.canJoinAllSpaces)
        }
    }

    func toggleFullScreen() {
        guard let window else { return }
        // Full screen needs a titled window; the title is removed again on exit.
        if !isFullScreen { window.styleMask.insert(.titled) }
        window.toggleFullScreen(nil)
    }

    func close() {
        window?.close()
    }

    func minimize() {
        window?.miniaturize(nil)
    }

    /// The standard Close and Minimize commands need title bar buttons, which a borderless
    /// window doesn't have, so ⌘W and ⌘M are handled here for this window.
    private func installKeyMonitor() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, let window = self.window, event.window === window,
                  let key = event.charactersIgnoringModifiers?.lowercased()
            else { return event }
            switch (event.modifierFlags.intersection([.command, .control, .option, .shift]), key) {
            case (.command, "w"): window.close()
            case (.command, "m"): window.miniaturize(nil)
            // The system's own full screen command would skip the title bar handling.
            case ([.command, .control], "f"): self.toggleFullScreen()
            default: return event
            }
            return nil
        }
    }

    private func clampToScreen(_ size: CGSize, window: NSWindow) -> CGSize {
        guard let visible = window.screen?.visibleFrame else { return size }
        let factor = min(1, visible.width * 0.95 / size.width, visible.height * 0.95 / size.height)
        return CGSize(width: size.width * factor, height: size.height * factor)
    }

    private func setSize(_ size: CGSize, of window: NSWindow) {
        let old = window.frame
        var frame = NSRect(x: old.midX - size.width / 2, y: old.midY - size.height / 2,
                           width: size.width, height: size.height)
        if let visible = window.screen?.visibleFrame {
            frame.origin.x = min(max(frame.minX, visible.minX), visible.maxX - frame.width)
            frame.origin.y = min(max(frame.minY, visible.minY), visible.maxY - frame.height)
        }
        window.setFrame(frame, display: true, animate: true)
    }
}

/// Hands the hosting NSWindow to a closure.
struct WindowAccessor: NSViewRepresentable {
    let onWindow: (NSWindow) -> Void

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { if let window = view.window { onWindow(window) } }
        return view
    }

    func updateNSView(_ view: NSView, context: Context) {
        if let window = view.window { onWindow(window) }
    }
}
