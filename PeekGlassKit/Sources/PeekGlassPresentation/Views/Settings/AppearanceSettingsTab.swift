import SwiftUI
import PeekGlassDomain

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
            Section(L10n.Menu.frame) {
                LabeledContent(L10n.Settings.finish) {
                    FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor,
                                hovered: $hoveredFrame)
                }
                Picker(selection: $settings.prefs.flipLandscape) {
                    Text(L10n.Settings.left).tag(false)
                    Text(L10n.Settings.right).tag(true)
                } label: {
                    Text(L10n.Settings.cameraSide)
                    Text(L10n.Settings.cameraSideFooter)
                }
            }
            Section(L10n.Settings.fullScreen) {
                BackgroundPicker(title: L10n.Settings.background, description: L10n.Settings.fullScreenBackgroundFooter,
                                 background: $settings.prefs.fullScreenBackground, none: .black,
                                 lastColor: $settings.prefs.fullScreenBackgroundColor,
                                 hovered: $hoveredBackground)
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
