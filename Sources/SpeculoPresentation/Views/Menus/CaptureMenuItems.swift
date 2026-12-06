import SwiftUI

/// Screenshot and recording commands for the focused device.
struct CaptureMenuItems: View {
    let context: MirrorContext?
    let settings: AppSettings

    var body: some View {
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
    }
}
