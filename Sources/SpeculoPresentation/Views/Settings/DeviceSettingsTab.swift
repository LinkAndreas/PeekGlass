import SwiftUI
import SpeculoDomain

/// How the device looks and sounds in its window.
struct DeviceSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                FramePicker(selection: $settings.prefs.frame)
            } header: {
                Text("Frame")
            } footer: {
                Text("Screenshots and recordings use the same frame unless you change it under Capture.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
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
                    Text("iOS doesn’t report which side it’s on.")
                }
                Toggle("Play device audio", isOn: $settings.prefs.playAudio)
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
