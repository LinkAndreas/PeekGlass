import AppKit
import SpeculoDomain
import SpeculoData
import SpeculoPresentation

/// Owns the composition root for the app's lifetime and forwards app lifecycle events to it.
final class AppDelegate: NSObject, NSApplicationDelegate {
    @MainActor let composition = AppComposition()

    /// The View menu has its own full-screen item, which first gives the borderless window a
    /// title bar; AppKit's would bypass that.
    func applicationWillFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(false, forKey: "NSFullScreenMenuItemEverywhere")
    }

    /// SwiftUI keeps the File, Edit and Help menus even when empty, and puts them back whenever
    /// it rebuilds the menu bar. With no documents, no text to edit and no help book there's
    /// nothing useful in them (Close is in the Window menu), so they're taken out each time.
    func applicationDidFinishLaunching(_ notification: Notification) {
        removeUnusedMenus()
        NotificationCenter.default.addObserver(
            forName: NSMenu.didAddItemNotification, object: nil, queue: .main
        ) { [weak self] note in
            guard (note.object as? NSMenu) === NSApp.mainMenu else { return }
            MainActor.assumeIsolated { self?.removeUnusedMenus() }
        }
    }

    @MainActor private func removeUnusedMenus() {
        guard let menu = NSApp.mainMenu else { return }
        for item in menu.items.reversed() where item.submenu === NSApp.helpMenu
            || ["File", "Edit", "Help"].contains(item.title) {
            menu.removeItem(item)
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
