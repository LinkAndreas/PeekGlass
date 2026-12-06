import SwiftUI

/// Plays the device's sound on this Mac.
struct SoundToggle: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Toggle("Play Sound", isOn: $settings.prefs.playAudio)
            .keyboardShortcut("m", modifiers: [.command, .shift])
    }
}
