import AppKit
import PeekGlassDomain
import PeekGlassData
import PeekGlassPresentation

/// Owns the composition root for the app's lifetime and forwards app lifecycle events to it.
final class AppDelegate: NSObject, NSApplicationDelegate {
    @MainActor let composition = AppComposition()

    /// Trims what AppKit adds to the menu bar on its own, through its supported switches:
    /// - View: AppKit's full-screen item, since PeekGlass's own first gives the borderless window
    ///   a title bar.
    /// - Edit: Start Dictation and Emoji & Symbols, as there's no text to edit.
    /// SwiftUI's own menus are left alone: removing or hiding them makes SwiftUI rebuild the
    /// menu bar over and over, which swallows clicks and hovers in every window. AutoFill stays
    /// for the same reason: its undocumented switch breaks pointer events too.
    func applicationWillFinishLaunching(_ notification: Notification) {
        let defaults = UserDefaults.standard
        defaults.set(false, forKey: "NSFullScreenMenuItemEverywhere")
        defaults.set(true, forKey: "NSDisabledDictationMenuItem")
        defaults.set(true, forKey: "NSDisabledCharacterPaletteMenuItem")
    }

    /// Demo mode only: fixes the appearance and opens Settings when asked to, so screenshots of
    /// the app come out the same in every language (see AppComposition.demoScreen(from:)).
    func applicationDidFinishLaunching(_ notification: Notification) {
        MainActor.assumeIsolated {
            guard composition.isDemo else { return }
            let arguments = UserDefaults.standard
            switch arguments.string(forKey: "PeekGlassDemoAppearance") {
            case "light": NSApp.appearance = NSAppearance(named: .aqua)
            case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
            default: break
            }
            if arguments.bool(forKey: "PeekGlassDemoSettings") {
                // Through the app menu's Settings… item, as SwiftUI offers no other way from here.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    guard let menu = NSApp.mainMenu?.items.first?.submenu,
                          let index = menu.items.firstIndex(where: { $0.keyEquivalent == "," }) else { return }
                    menu.performActionForItem(at: index)
                }
            }
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        MainActor.assumeIsolated { composition.settings.prefs.quitWhenLastWindowCloses }
    }

    /// Clicking the Dock icon with no windows open brings back a window waiting for a device.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        true
    }

    /// Picks up permission changes made in System Settings and devices plugged in meanwhile.
    func applicationDidBecomeActive(_ notification: Notification) {
        MainActor.assumeIsolated { composition.devices.refresh() }
    }

    /// Stops running recordings and waits until their files are finalised before quitting.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        MainActor.assumeIsolated {
            var replied = false
            let reply = {
                guard !replied else { return }
                replied = true
                sender.reply(toApplicationShouldTerminate: true)
            }
            guard composition.recordings.finishAll(then: reply) else { return .terminateNow }
            // Never let a stuck writer keep the app from quitting.
            DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: reply)
            return .terminateLater
        }
    }
}
