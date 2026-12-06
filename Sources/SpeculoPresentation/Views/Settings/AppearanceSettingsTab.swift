import SwiftUI
import SpeculoDomain

/// How the device looks on the Mac: its frame, which way it faces, and full screen.
struct AppearanceSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Frame") {
                FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
            }
            Section {
                Picker("Camera in landscape", selection: $settings.prefs.flipLandscape) {
                    Text("Left").tag(false)
                    Text("Right").tag(true)
                }
            } footer: {
                SettingsFootnote("iOS doesn’t report which side the camera is on when the device is turned.")
            }
            Section("Full-Screen Background") {
                BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
