import SwiftUI
import SpeculoDomain

/// How the device looks on the Mac: its frame and full screen, shown in one preview at the top
/// that also follows the pointer over the swatches, and which side the camera is on sideways.
struct AppearanceSettingsTab: View {
    let settings: AppSettings
    @State private var hoveredFrame: FrameStyle?
    @State private var hoveredBackground: CaptureBackground?

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        Form {
            Section {
                PreviewRow {
                    AppearancePreview(background: hoveredBackground ?? prefs.fullScreenBackground,
                                      frameColor: previewFrameColor)
                }
            }
            Section("Frame") {
                LabeledContent("Finish") {
                    FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor,
                                hovered: $hoveredFrame)
                }
                Picker(selection: $settings.prefs.flipLandscape) {
                    Text("Left").tag(false)
                    Text("Right").tag(true)
                } label: {
                    Text("Camera in landscape")
                    Text("Switch sides if the camera cutout shows on the wrong side.")
                }
            }
            Section("Full Screen") {
                LabeledContent {
                    BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black,
                                     lastColor: $settings.prefs.fullScreenBackgroundColor,
                                     hovered: $hoveredBackground)
                } label: {
                    Text("Background")
                    Text("Shown around the device in full screen.")
                }
            }
        }
        .modifier(SettingsForm())
    }

    /// The hovered finish if any, else the chosen one.
    private var previewFrameColor: RGBA? {
        guard let hoveredFrame else { return settings.prefs.frameColor }
        return hoveredFrame == .custom ? settings.prefs.customFrameColor : hoveredFrame.color
    }
}
