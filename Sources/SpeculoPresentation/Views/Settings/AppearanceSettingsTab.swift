import SwiftUI
import SpeculoDomain

/// How the device looks on the Mac: its frame, which way it faces, and full screen, all shown
/// in one preview at the top that also follows the pointer over the swatches.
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
                                      frameColor: previewFrameColor,
                                      cameraOnRight: prefs.flipLandscape)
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
                    Text("Camera when turned sideways")
                    Text("iOS doesn’t tell Speculo which way the device is turned.")
                }
            }
            Section("Full Screen") {
                LabeledContent {
                    BackgroundPicker(background: $settings.prefs.fullScreenBackground, none: .black,
                                     hovered: $hoveredBackground)
                } label: {
                    Text("Background")
                    Text("Around the device in full screen.")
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
