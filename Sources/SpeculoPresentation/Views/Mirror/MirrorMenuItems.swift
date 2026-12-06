import SwiftUI
import SpeculoDomain

/// The Device menu, shared by the menu bar and the right-click menu.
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

        Picker("Frame", selection: $settings.prefs.frame) {
            ForEach(FrameStyle.allCases) { style in
                Text(style.title).tag(style)
            }
        }

        Toggle("Camera on Right in Landscape", isOn: $settings.prefs.flipLandscape)

        Toggle("Play Sound", isOn: $settings.prefs.playAudio)
            .keyboardShortcut("m", modifiers: [.command, .shift])

        Divider()

        Section("Size") {
            ForEach(SizePreset.allCases) { preset in
                Toggle(preset.title, isOn: Binding(
                    get: { context?.window.sizePreset == preset },
                    set: { _ in context?.window.apply(preset) }
                ))
                .keyboardShortcut(preset.shortcut)
                .disabled(context == nil || context?.window.isFullScreen == true)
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
    }
}
