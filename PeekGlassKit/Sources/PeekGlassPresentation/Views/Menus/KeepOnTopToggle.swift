import SwiftUI

/// Floats the focused window above other apps.
struct KeepOnTopToggle: View {
    let context: MirrorContext?

    var body: some View {
        Toggle(L10n.Menu.keepOnTop, isOn: Binding(
            get: { context?.window.isPinned ?? false },
            set: { _ in context?.window.togglePin() }
        ))
        .keyboardShortcut("t", modifiers: [.command, .option])
        .disabled(context == nil)
    }
}
