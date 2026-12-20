import SwiftUI
import PeekGlassDomain

/// How the device looks on the Mac: its frame, which side the camera is on sideways, and what
/// surrounds it in full screen. The preview stays beside the controls and follows the pointer
/// over the swatches.
struct DeviceSettingsTab: View {
    let settings: AppSettings
    @State private var hoveredFrame: FrameStyle?
    @State private var hoveredBackground: CaptureBackground?
    /// The finish to bring back when the frame is shown again.
    @AppStorage("settings.lastFinish") private var lastFinish = FrameStyle.dark.storageKey

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        HStack(alignment: .top, spacing: 0) {
            PreviewColumn(caption: caption, isPreviewing: hoveredFrame != nil || hoveredBackground != nil) {
                AppearancePreview(background: hoveredBackground ?? prefs.fullScreenBackground,
                                  frameColor: previewFrameColor)
            }
            Form {
                Section(L10n.Menu.frame) {
                    Toggle(isOn: showFrame) {
                        Text(L10n.Settings.showFrame)
                        Text(L10n.Settings.showFrameFooter)
                    }
                    LabeledContent {
                        FramePicker(frame: $settings.prefs.frame, customColor: $settings.prefs.customFrameColor,
                                    hovered: $hoveredFrame)
                    } label: {
                        Text(L10n.Settings.finish)
                        if !prefs.showBezel { Text(L10n.Settings.finishNeedsFrame) }
                    }
                    .disabled(!prefs.showBezel)
                    CameraSidePicker(cameraOnRight: $settings.prefs.flipLandscape, frameColor: prefs.frameColor)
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
        .onChange(of: prefs.frame) { if prefs.frame != .none { lastFinish = prefs.frame.storageKey } }
    }

    /// On brings back the last finish; off hides the frame.
    private var showFrame: Binding<Bool> {
        Binding {
            settings.prefs.showBezel
        } set: { show in
            ColorPanel.shared.stopEditing()
            settings.prefs.frame = show ? FrameStyle(storageKey: lastFinish) : .none
        }
    }

    /// The hovered finish if any, else the chosen one.
    private var previewFrameColor: RGBA? {
        guard let hoveredFrame else { return settings.prefs.frameColor }
        return hoveredFrame == .custom ? settings.prefs.customFrameColor : hoveredFrame.color
    }

    /// “Frame: Titanium · Background: Black”: the frame shown and the full-screen background
    /// shown, labelled, since both are often a color (“Black · Black” said neither).
    private var caption: String {
        let frame = hoveredFrame ?? settings.prefs.frame
        let background = hoveredBackground ?? settings.prefs.fullScreenBackground
        return L10n.Settings.devicePreviewCaption(frame: frame.title, background: background.title(none: .black))
    }
}
