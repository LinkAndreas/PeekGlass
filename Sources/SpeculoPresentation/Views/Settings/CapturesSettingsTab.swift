import SwiftUI
import SpeculoDomain

/// How screenshots and recordings look, with a live preview.
struct CapturesSettingsTab: View {
    let settings: AppSettings

    var body: some View {
        @Bindable var settings = settings
        let style = settings.prefs.captureStyle
        Form {
            Section {
                StylePreview(style: style, frameColor: settings.prefs.forCapture.frameColor,
                             statusBarTime: settings.prefs.cleanStatusBar ? settings.prefs.statusBarTime : nil)
                    .frame(height: 190)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                Toggle("Include device frame", isOn: $settings.prefs.includeFrameInCaptures)
                Toggle(isOn: $settings.prefs.cleanStatusBar) {
                    Text("Clean status bar")
                    Text("Shows full signal and battery and the time below, like product screenshots.")
                }
                if settings.prefs.cleanStatusBar {
                    TextField("Time", text: Binding(
                        get: { settings.prefs.statusBarTime },
                        set: { settings.prefs.statusBarTime = $0.isEmpty ? Preferences.defaultStatusBarTime : $0 }
                    ), prompt: Text(Preferences.defaultStatusBarTime))
                    .multilineTextAlignment(.trailing)
                }
            }
            Section("Background") {
                BackgroundPicker(background: $settings.prefs.captureStyle.background)
                BackgroundDetail(background: $settings.prefs.captureStyle.background)
            }
            Section {
                LabeledContent("Padding") {
                    Slider(value: $settings.prefs.captureStyle.padding, in: CaptureStyle.paddingRange)
                        .labelsHidden()
                        .frame(width: 200)
                }
                Toggle("Shadow", isOn: $settings.prefs.captureStyle.shadow)
                Picker("Canvas", selection: $settings.prefs.captureStyle.aspect) {
                    ForEach(CaptureAspect.allCases) { aspect in
                        Text(aspect.title).tag(aspect)
                    }
                }
            } footer: {
                if style.isPlain {
                    Text("Choose a background to add padding, a shadow or a canvas size.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .disabled(style.isPlain)
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
    }
}
