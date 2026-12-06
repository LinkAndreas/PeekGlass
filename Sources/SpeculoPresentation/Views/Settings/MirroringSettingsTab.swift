import SwiftUI
import SpeculoDomain

/// How the device is shown and heard.
struct MirroringSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                Picker("Frame", selection: $settings.prefs.frame) {
                    ForEach(FrameStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.segmented)
                Toggle(isOn: $settings.prefs.flipLandscape) {
                    Text("Camera on right in landscape")
                    Text("iOS doesn’t tell which way the device is turned; flip it if the cutout is on the wrong side.")
                }
            }
            Section {
                Toggle("Play device sound", isOn: $settings.prefs.playAudio)
            }
        }
        .formStyle(.grouped)
    }
}
