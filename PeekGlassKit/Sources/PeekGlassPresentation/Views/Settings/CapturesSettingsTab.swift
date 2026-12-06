import SwiftUI
import PeekGlassDomain

/// How screenshots and recordings look, with a live preview that also follows the pointer over
/// the background swatches. Options that only matter on a
/// background appear once one is chosen.
struct CapturesSettingsTab: View {
    let settings: AppSettings
    @State private var hoveredBackground: CaptureBackground?

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        let style = prefs.captureStyle
        let previewStyle = hoveredBackground.map { CaptureStyle(background: $0, padding: style.padding,
                                                               shadow: style.shadow, aspect: style.aspect) } ?? style
        Form {
            Section {
                PreviewRow {
                    StylePreview(style: previewStyle, frameColor: prefs.forCapture.frameColor)
                        .frame(height: 200)
                }
                Picker(selection: $settings.prefs.includeFrameInCaptures) {
                    Text(L10n.Settings.sameAsWindow).tag(true)
                    Text(L10n.Settings.captureFrameNone).tag(false)
                } label: {
                    Text(L10n.Menu.frame)
                    Text(L10n.Settings.captureFrameFooter)
                }
                BackgroundPicker(title: L10n.Settings.background, description: L10n.Settings.captureBackgroundFooter,
                                 background: $settings.prefs.captureStyle.background,
                                 lastColor: $settings.prefs.captureBackgroundColor,
                                 hovered: $hoveredBackground)
            }
            if !style.isPlain {
                Section(L10n.Settings.layout) {
                    LabeledContent(L10n.Settings.padding) {
                        Slider(value: $settings.prefs.captureStyle.padding, in: CaptureStyle.paddingRange)
                            .labelsHidden()
                            .frame(width: 220)
                    }
                    Toggle(L10n.Settings.dropShadow, isOn: $settings.prefs.captureStyle.shadow)
                    Picker(selection: $settings.prefs.captureStyle.aspect) {
                        ForEach(CaptureAspect.allCases) { aspect in
                            Text(aspect.title).tag(aspect)
                        }
                    } label: {
                        Text(L10n.Settings.aspectRatio)
                    }
                }
            }
        }
        .modifier(SettingsForm())
        .animation(.snappy, value: style.isPlain)
    }
}
