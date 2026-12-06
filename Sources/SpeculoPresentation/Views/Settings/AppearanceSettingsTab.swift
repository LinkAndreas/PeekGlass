import SwiftUI
import SpeculoDomain

/// How the device looks on the Mac: its frame, which way it faces, and full screen. The mirror
/// window shows frame changes as they're made; only full screen, which can't be seen from here,
/// gets a preview.
struct AppearanceSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Frame") {
                LabeledContent("Finish") {
                    FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
                }
                LabeledContent {
                    LandscapeCameraPicker(cameraOnRight: $settings.prefs.flipLandscape,
                                          frameColor: settings.prefs.frameColor)
                } label: {
                    Text("Camera when turned sideways")
                    Text("iOS doesn’t tell Speculo which way the device is turned.")
                }
            }
            Section("Full Screen") {
                PreviewRow {
                    FullScreenPreview(background: settings.prefs.fullScreenBackground,
                                      frameColor: settings.prefs.frameColor)
                } caption: {
                    LabeledContent("Background") {
                        BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black)
                    }
                }
            }
        }
        .modifier(SettingsForm())
    }
}
