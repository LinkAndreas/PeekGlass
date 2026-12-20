import AppKit
import Observation
import SwiftUI
import PeekGlassDomain
import PeekGlassShared

/// Turns a SwiftUI window into a frameless, draggable, aspect-locked device window.
@MainActor @Observable
final class WindowController {
    private(set) var isPinned = false
    private(set) var isFullScreen = false
    /// The size preset the window was last set to; cleared when it is resized by hand.
    private(set) var sizePreset: SizePreset?

    @ObservationIgnored private weak var window: NSWindow?
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var keyMonitor: Any?
    /// The device's real-world size at the last resize, to keep its scale when the display changes.
    @ObservationIgnored private var lastPhysical: CGSize?
    @ObservationIgnored private var lastDevice: ResolvedDisplay?
    /// The window frame and pointer location when the current resize drag began.
    @ObservationIgnored private var resizeStart: (frame: NSRect, mouse: NSPoint)?
    /// The window origin and pointer location when the current move drag began.
    @ObservationIgnored private var moveStart: (origin: NSPoint, mouse: NSPoint)?
    /// What the window currently shows, for the size presets.
    @ObservationIgnored private var shown: (layout: DeviceLayout, bezel: Bool)?
    /// The latest size change asked for in full screen, applied on leaving it.
    @ObservationIgnored private var resizeAfterFullScreen: (layout: DeviceLayout, prefs: Preferences)?
    /// Counts full-screen toggles, so only the latest one's refusal check acts.
    @ObservationIgnored private var fullScreenToggles = 0

    /// The smallest long edge a window can be resized to.
    static let minimumLongEdge: CGFloat = 180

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

    /// Returns whether `window` is newly attached.
    @discardableResult
    func attach(_ window: NSWindow) -> Bool {
        guard self.window !== window else { return false }
        self.window = window
        // Borderless: a titled window draws a hairline border and a hard-edged system
        // shadow around transparent content. `.resizable` keeps it able to become key.
        window.styleMask = [.borderless, .closable, .resizable, .miniaturizable, .fullSizeContentView]
        installKeyMonitor()
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = false
        // A borderless window hosting SwiftUI content doesn't move by its background;
        // a SwiftUI drag gesture moves it instead (see `move()`).
        window.isMovableByWindowBackground = false
        // Mirror windows are reopened for connected devices at launch; restoring them
        // as well brings back windows without their device.
        window.isRestorable = false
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
                        // The device may have turned, or the frame changed, in full screen.
                        if let pending = self.resizeAfterFullScreen {
                            self.resizeAfterFullScreen = nil
                            self.resize(layout: pending.layout, prefs: pending.prefs)
                        }
                    }
                }
            }
        }
        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification, object: window, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.detach() }
        })
        return true
    }

    /// Stops listening once the window closes.
    private func detach() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
    }

    /// Moves the window with the pointer while the device is dragged.
    func move() {
        guard let window, !isFullScreen else { return }
        let mouse = pointerLocation(in: window)
        if moveStart == nil { moveStart = (window.frame.origin, mouse) }
        guard let (origin, start) = moveStart else { return }
        window.setFrameOrigin(NSPoint(x: origin.x + mouse.x - start.x, y: origin.y + mouse.y - start.y))
    }

    func endMove() {
        moveStart = nil
    }

    /// Locks the aspect ratio and keeps the device at the same real-world scale, so rotating
    /// it rotates the window, and unfolding an iPhone Duo grows the window like the device.
    func resize(layout: DeviceLayout, prefs: Preferences) {
        guard let window else { return }
        guard !isFullScreen else {
            resizeAfterFullScreen = (layout, prefs)
            return
        }
        let device = layout.contentSize(bezel: prefs.showBezel)
        guard device.width > 0, device.height > 0 else { return }
        // Nothing changed: recomputing from the window's rounded frame would only creep.
        if let shown, shown.layout == layout, shown.bezel == prefs.showBezel { return }
        let content = Self.windowSize(for: device)
        window.contentAspectRatio = content
        shown = (layout, prefs.showBezel)

        let physical = Self.windowSize(for: layout.physicalSize(bezel: prefs.showBezel))
        let target: CGSize
        // Same device, rotated or folded: keep its scale. A different device (or the first
        // picture replacing the placeholder size) keeps the window's long edge instead.
        let sameDevice = lastDevice?.isSameDevice(as: layout.device) ?? false
        if sameDevice, let lastPhysical, lastPhysical.width > 0 {
            let pointsPerInch = window.frame.width / lastPhysical.width
            target = CGSize(width: physical.width * pointsPerInch, height: physical.height * pointsPerInch)
        } else {
            sizePreset = nil
            let longEdge = max(window.frame.width, window.frame.height)
            target = content.width >= content.height
                ? CGSize(width: longEdge, height: longEdge * content.height / content.width)
                : CGSize(width: longEdge * content.width / content.height, height: longEdge)
        }
        let fitted = clampToScreen(target, window: window)
        lastPhysical = CGSize(width: physical.width * fitted.width / target.width,
                              height: physical.height * fitted.height / target.height)
        lastDevice = layout.device
        setSize(fitted, of: window)
    }

    /// Follows the pointer while a corner is dragged, keeping the aspect ratio. The opposite
    /// corner stays put.
    func resize(dragging edge: ResizeEdge) {
        guard let window, !isFullScreen else { return }
        let mouse = pointerLocation(in: window)
        if resizeStart == nil { resizeStart = (window.frame, mouse) }
        sizePreset = nil
        guard let (start, origin) = resizeStart, start.width > 0, start.height > 0 else { return }

        // Screen coordinates grow upwards, so dragging the top edge up grows the window.
        let dx = (mouse.x - origin.x) * CGFloat(edge.horizontal)
        let dy = (origin.y - mouse.y) * CGFloat(edge.vertical)
        var scale = max((start.width + dx) / start.width, (start.height + dy) / start.height)

        let longEdge = max(start.width, start.height)
        scale = max(scale, Self.minimumLongEdge / longEdge)
        if let visible = window.screen?.visibleFrame {
            scale = min(scale, visible.width / start.width, visible.height / start.height)
        }
        let size = CGSize(width: start.width * scale, height: start.height * scale)

        let x = edge.horizontal > 0 ? start.minX : start.maxX - size.width
        let y = edge.vertical < 0 ? start.minY : start.maxY - size.height
        window.setFrame(NSRect(origin: CGPoint(x: x, y: y), size: size), display: true)
    }

    /// Sizes the window to `preset`, or as close as the screen allows.
    func apply(_ preset: SizePreset) {
        guard let window, !isFullScreen, let shown, let screen = window.screen else { return }
        let device: CGSize
        if let scale = preset.pixelScale {
            let pixels = shown.layout.contentSize(bezel: shown.bezel)
            let factor = scale / screen.backingScaleFactor
            device = CGSize(width: pixels.width * factor, height: pixels.height * factor)
        } else {
            let inches = shown.layout.physicalSize(bezel: shown.bezel)
            let pointsPerInch = Self.pointsPerInch(of: screen)
            device = CGSize(width: inches.width * pointsPerInch, height: inches.height * pointsPerInch)
        }
        let target = Self.windowSize(for: device)
        let fitted = clampToScreen(target, window: window)
        let physical = Self.windowSize(for: shown.layout.physicalSize(bezel: shown.bezel))
        lastPhysical = CGSize(width: physical.width * fitted.width / target.width,
                              height: physical.height * fitted.height / target.height)
        lastDevice = shown.layout.device
        sizePreset = preset
        setSize(fitted, of: window)
    }

    /// Points per real-world inch on `screen`, from the size the display reports.
    private static func pointsPerInch(of screen: NSScreen) -> CGFloat {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        guard let id = screen.deviceDescription[key] as? CGDirectDisplayID else { return 110 }
        let millimetres = CGDisplayScreenSize(id).width
        guard millimetres > 0 else { return 110 }
        return screen.frame.width / (millimetres / 25.4)
    }

    /// Where the drag event being handled happened, in screen coordinates. Taken from the event
    /// rather than the current pointer so it stays right while the window moves under it.
    private func pointerLocation(in window: NSWindow) -> NSPoint {
        guard let event = NSApp.currentEvent, event.window === window,
              [.leftMouseDown, .leftMouseDragged, .leftMouseUp].contains(event.type),
              let location = event.cgEvent?.location,
              let primary = NSScreen.screens.first
        else { return NSEvent.mouseLocation }
        // Quartz event coordinates start at the top left of the main display.
        return NSPoint(x: location.x, y: primary.frame.maxY - location.y)
    }

    func endResize() {
        resizeStart = nil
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
        if !isFullScreen {
            window.styleMask.insert(.titled)
            // Changing the style mask can make SwiftUI mark the window as unable to go full
            // screen, and AppKit then refuses; say again that it can.
            window.collectionBehavior.remove(.fullScreenNone)
            window.collectionBehavior.insert(.fullScreenPrimary)
        }
        window.toggleFullScreen(nil)
        fullScreenToggles += 1
        let toggle = fullScreenToggles
        // AppKit tells only the window's delegate (SwiftUI's) when full screen is refused, so
        // check once the transition would have finished, and put the window back if it failed.
        // A later toggle supersedes this check: run mid-transition, it would strip the title bar
        // full screen needs.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self, weak window] in
            MainActor.assumeIsolated {
                guard let self, let window, toggle == self.fullScreenToggles,
                      !window.styleMask.contains(.fullScreen) else { return }
                self.isFullScreen = false
                window.backgroundColor = .clear
                window.styleMask.remove(.titled)
            }
        }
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
