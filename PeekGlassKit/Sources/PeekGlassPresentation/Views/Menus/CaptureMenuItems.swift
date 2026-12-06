import SwiftUI

/// Screenshot and recording commands for the focused device. The menu bar shows Copy
/// Screenshot in the Edit menu instead (`includesCopy: false`).
struct CaptureMenuItems: View {
    let context: MirrorContext?
    let settings: AppSettings
    var includesCopy = true

    var body: some View {
        let session = context?.session
        let canCapture = session?.canCapture ?? false
        let isRecording = session?.isRecording ?? false

        Button("Save Screenshot") { session?.saveScreenshot(prefs: settings.prefs) }
            .keyboardShortcut("s")
            .disabled(!canCapture)

        if includesCopy {
            CopyScreenshotButton(context: context, settings: settings)
        }

        Button(isRecording ? "Stop Recording" : "Start Recording") { session?.toggleRecording(prefs: settings.prefs) }
            .keyboardShortcut("r")
            .disabled(!canCapture && !isRecording)
    }
}
