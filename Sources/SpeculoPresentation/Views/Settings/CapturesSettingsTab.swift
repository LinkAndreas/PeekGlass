import SwiftUI
import SpeculoDomain

/// How screenshots and recordings look, with a live preview. Options that only matter on a
/// background appear once one is chosen.
struct CapturesSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        let prefs = settings.prefs
        let style = prefs.captureStyle
        Form {
            Section {
                PreviewRow {
                    StylePreview(style: style, frameColor: prefs.forCapture.frameColor)
                        .frame(height: 200)
                }
                Picker(selection: $settings.prefs.includeFrameInCaptures) {
                    Text("Same as Window").tag(true)
                    Text("None").tag(false)
                } label: {
                    Text("Frame")
                    Text("None captures the bare screen.")
                }
            }
            Section("Background") {
                PreviewRow {
                    BackgroundPicker(background: $settings.prefs.captureStyle.background)
                } caption: {
                    BackgroundCaption(background: $settings.prefs.captureStyle.background, none: .transparent)
                }
                if !style.isPlain {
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
