import AppKit
import SpeculoDomain
import SpeculoData
import SpeculoPresentation

/// Owns the composition root for the app's lifetime and forwards app lifecycle events to it.
final class AppDelegate: NSObject, NSApplicationDelegate {
    @MainActor let composition = AppComposition()

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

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
