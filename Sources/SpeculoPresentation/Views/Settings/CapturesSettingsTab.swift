import SwiftUI
import SpeculoDomain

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
                    Text("Same as Window").tag(true)
                    Text("None").tag(false)
                } label: {
                    Text("Frame")
                    Text("None captures the bare screen.")
                }
                LabeledContent("Background") {
                    BackgroundPicker(background: $settings.prefs.captureStyle.background, hovered: $hoveredBackground)
                }
            }
            if !style.isPlain {
                Section("Layout") {
                    LabeledContent("Padding") {
                        Slider(value: $settings.prefs.captureStyle.padding, in: CaptureStyle.paddingRange)
                            .labelsHidden()
                            .frame(width: 220)
                    }
                    Toggle("Shadow", isOn: $settings.prefs.captureStyle.shadow)
                    Picker(selection: $settings.prefs.captureStyle.aspect) {
                        ForEach(CaptureAspect.allCases) { aspect in
                            Text(aspect.title).tag(aspect)
                        }
                    } label: {
                        Text("Canvas")
                        Text("Automatic fits the device; the others suit social posts.")
                    }
                }
            }
        }
        .modifier(SettingsForm())
        .animation(.snappy, value: style.isPlain)
    }
}
