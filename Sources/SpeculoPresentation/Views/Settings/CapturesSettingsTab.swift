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
                StylePreview(style: style, frameColor: prefs.forCapture.frameColor,
                             statusBarTime: prefs.cleanStatusBar ? prefs.statusBarTime : nil)
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                Picker("Frame", selection: $settings.prefs.includeFrameInCaptures) {
                    Text("Same as Window").tag(true)
                    Text("None").tag(false)
                }
                Picker("Status bar", selection: $settings.prefs.cleanStatusBar) {
                    Text("As on Device").tag(false)
                    Text("Clean").tag(true)
                }
                if prefs.cleanStatusBar {
                    TextField("Time", text: Binding(
                        get: { settings.prefs.statusBarTime },
                        set: { settings.prefs.statusBarTime = $0.isEmpty ? Preferences.defaultStatusBarTime : $0 }
                    ), prompt: Text(Preferences.defaultStatusBarTime))
                    .multilineTextAlignment(.trailing)
                }
            } footer: {
                if prefs.cleanStatusBar {
                    SettingsFootnote("A clean status bar shows this time with full signal and battery.")
                }
            }
            Section("Background") {
                BackgroundPicker(background: $settings.prefs.captureStyle.background)
                if !style.isPlain {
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
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .animation(.snappy, value: style.isPlain)
        .animation(.snappy, value: prefs.cleanStatusBar)
    }
}
