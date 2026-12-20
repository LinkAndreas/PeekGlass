import SwiftUI
import PeekGlassDomain

/// How screenshots and recordings look, with a live preview beside the controls that also
/// follows the pointer over the background swatches. The layout options stay in place without
/// a background, dimmed with the reason, so the window doesn't jump.
struct CapturesSettingsTab: View {
    let settings: AppSettings
    @State private var hoveredBackground: CaptureBackground?

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        let style = prefs.captureStyle
        let previewStyle = hoveredBackground.map { CaptureStyle(background: $0, padding: style.padding,
                                                               shadow: style.shadow, aspect: style.aspect) } ?? style
        HStack(alignment: .top, spacing: 0) {
            PreviewColumn(caption: caption(previewStyle), isPreviewing: hoveredBackground != nil) {
                StylePreview(style: previewStyle, frameColor: prefs.forCapture.frameColor)
                    .padding(12)
                    .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            Form {
                Section(L10n.Settings.look) {
                    Toggle(isOn: $settings.prefs.includeFrameInCaptures) {
                        Text(L10n.Settings.includeFrame)
                        Text(frameDetail)
                    }
                    BackgroundPicker(title: L10n.Settings.background, description: L10n.Settings.captureBackgroundFooter,
                                     background: $settings.prefs.captureStyle.background,
                                     lastColor: $settings.prefs.captureBackgroundColor,
                                     hovered: $hoveredBackground)
                }
                Section {
                    PaddingSlider(padding: $settings.prefs.captureStyle.padding)
                    Toggle(L10n.Settings.dropShadow, isOn: $settings.prefs.captureStyle.shadow)
                    AspectPicker(aspect: $settings.prefs.captureStyle.aspect)
                } header: {
                    Text(L10n.Settings.layout)
                } footer: {
                    if style.isPlain {
                        Text(L10n.Settings.layoutNeedsBackground)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .disabled(style.isPlain)
            }
            .modifier(SettingsForm())
        }
    }

    /// Says which finish is used, or why there is none.
    private var frameDetail: String {
        let prefs = settings.prefs
        guard prefs.includeFrameInCaptures else { return L10n.Settings.includeFrameOff }
        guard prefs.showBezel else { return L10n.Settings.frameOffInDevice }
        return L10n.Settings.includeFrameUses(prefs.frame.title)
    }

    /// “Sunset · 16:9”, or “Transparent” without a background (the picker's “None” alone
    /// wouldn't say what the preview shows).
    private func caption(_ style: CaptureStyle) -> String {
        guard !style.isPlain else { return L10n.Background.transparent }
        return "\(style.background.title(none: .transparent)) · \(style.aspect.shortTitle)"
    }
}
