import SwiftUI
import SpeculoDomain

/// How the device looks on the Mac: its frame, which way it faces, and full screen.
struct AppearanceSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Frame") {
                PreviewRow {
                    FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
                }
                FrameCaption(frame: settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
            }
            Section("Landscape") {
                Picker(selection: $settings.prefs.flipLandscape) {
                    Text("Left").tag(false)
                    Text("Right").tag(true)
                } label: {
                    Text("Camera side")
                    Text("iOS doesn’t report which way the device is turned.")
                }
            }
            Section("Full Screen") {
                PreviewRow {
                    VStack(spacing: 18) {
                        FullScreenPreview(background: settings.prefs.fullScreenBackground,
                                          frameColor: settings.prefs.frameColor)
                        BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black)
                    }
                }
                BackgroundCaption(background: $settings.prefs.fullScreenBackground, none: .black)
            }
        }
        .modifier(SettingsForm())
    }
}
