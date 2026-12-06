import SwiftUI

/// Copies a screenshot of the focused device to the clipboard.
struct CopyScreenshotButton: View {
    let context: MirrorContext?
    let settings: AppSettings

    var body: some View {
        Button(L10n.Menu.copyScreenshot) { context?.session.copyScreenshot(prefs: settings.prefs) }
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(!(context?.session.canCapture ?? false))
    }
}
