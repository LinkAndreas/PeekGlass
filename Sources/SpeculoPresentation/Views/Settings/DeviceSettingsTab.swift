import SwiftUI
import SpeculoDomain

/// How the device looks and sounds in its window.
struct DeviceSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Frame") {
                FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
            }
            Section {
                LabeledContent {
                    Picker("Camera in landscape", selection: $settings.prefs.flipLandscape) {
                        Text("Left").tag(false)
                        Text("Right").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .fixedSize()
                } label: {
                    Text("Camera in landscape")
                    Text("The side of the screen the camera is on.")
                }
                Toggle("Play device sound", isOn: $settings.prefs.playAudio)
            }
            Section {
                BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black)
                BackgroundDetail(background: $settings.prefs.fullScreenBackground)
            } header: {
                Text("Full-Screen Background")
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
