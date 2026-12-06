import SwiftUI
import PeekGlassDomain

/// The size presets of the focused window.
struct SizeMenuItems: View {
    let context: MirrorContext?

    var body: some View {
        ForEach(SizePreset.allCases) { preset in
            Toggle(preset.title, isOn: Binding(
                get: { context?.window.sizePreset == preset },
                set: { _ in context?.window.apply(preset) }
            ))
            .keyboardShortcut(preset.shortcut)
            .disabled(context == nil || context?.window.isFullScreen == true)
        }
    }
}
