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
                } caption: {
                    FrameCaption(frame: settings.prefs.frame, customColor: $settings.prefs.customFrameColor)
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
                    VStack(spacing: 18) {
                        FullScreenPreview(background: settings.prefs.fullScreenBackground,
                                          frameColor: settings.prefs.frameColor)
                        BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black)
                    }
                } caption: {
                    BackgroundCaption(background: $settings.prefs.fullScreenBackground, none: .black)
                }
            }
        }
        .modifier(SettingsForm())
    }
}
