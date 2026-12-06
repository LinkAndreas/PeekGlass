import CoreImage
import SwiftUI

struct SettingsView: View {
    var body: some View {
        TabView {
            DeviceSettings().tabItem { Label("Device", systemImage: "iphone") }
            CaptureSettings().tabItem { Label("Capture", systemImage: "camera") }
            GeneralSettings().tabItem { Label("General", systemImage: "gearshape") }
        }
        .frame(width: 560)
    }
}

private struct DeviceSettings: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Toggle("Show device bezel", isOn: $settings.prefs.showBezel)

            LabeledContent("Bezel color") {
                VStack(alignment: .leading, spacing: 10) {
                    LazyVGrid(columns: Array(repeating: GridItem(.fixed(26), spacing: 8), count: 6), spacing: 8) {
                        ForEach(BezelPreset.all) { preset in
                            Swatch(name: preset.name, fill: AnyShapeStyle(preset.color.color),
                                   selected: settings.prefs.bezelColor == preset.color) {
                                settings.prefs.bezelColor = preset.color
                            }
                        }
                    }
                    ColorPicker("Custom color", selection: $settings.prefs.bezelColor.asColor, supportsOpacity: false)
                }
            }
            .disabled(!settings.prefs.showBezel)

            Toggle(isOn: $settings.prefs.flipLandscape) {
                Text("Cutout on the right in landscape")
                Text("iOS doesn't report which way the device is turned. Flip this if the Dynamic Island or notch is on the wrong side.")
            }

            Section("Preview") {
                FramePreview(prefs: settings.prefs)
            }
        }
        .formStyle(.grouped)
    }
}

private struct CaptureSettings: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Output") {
                Picker("Screenshots", selection: $settings.prefs.screenshotStyle) {
                    ForEach(CaptureStyle.allCases) { Text($0.title).tag($0) }
                }
                Picker("Recordings", selection: $settings.prefs.recordingStyle) {
                    ForEach(CaptureStyle.allCases) { Text($0.title).tag($0) }
                }
                Toggle("Copy screenshots to the clipboard", isOn: $settings.prefs.copyScreenshots)
                Toggle("Record device audio", isOn: $settings.prefs.recordAudio)
                FolderRow(title: "Save screenshots to", folder: $settings.prefs.screenshotFolder,
                          current: settings.prefs.screenshotDirectory)
                FolderRow(title: "Save recordings to", folder: $settings.prefs.recordingFolder,
                          current: settings.prefs.recordingDirectory)
            }

            Section("Backdrop") {
                Picker("Style", selection: $settings.prefs.backdrop) {
                    ForEach(BackdropStyle.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                if settings.prefs.backdrop != .transparent {
                    ColorPicker(settings.prefs.backdrop == .gradient ? "From" : "Color",
                                selection: $settings.prefs.backdropColor1.asColor, supportsOpacity: false)
                    if settings.prefs.backdrop == .gradient {
                        ColorPicker("To", selection: $settings.prefs.backdropColor2.asColor, supportsOpacity: false)
                        LabeledContent("Presets") {
                            HStack(spacing: 8) {
                                ForEach(BackdropPreset.all) { preset in
                                    Swatch(name: preset.name, fill: AnyShapeStyle(LinearGradient(colors: [preset.first.color, preset.second.color],
                                                                              startPoint: .topLeading, endPoint: .bottomTrailing)),
                                           selected: settings.prefs.backdropColor1 == preset.first
                                               && settings.prefs.backdropColor2 == preset.second) {
                                        settings.prefs.backdropColor1 = preset.first
                                        settings.prefs.backdropColor2 = preset.second
                                    }
                                }
                            }
                        }
                    }
                } else {
                    Text("Framed screenshots and recordings keep a transparent background. Recordings use HEVC with alpha.")
                        .font(.caption).foregroundStyle(.secondary)
                }

                LabeledContent("Padding") {
                    HStack {
                        Slider(value: $settings.prefs.backdropPadding, in: 0...0.4)
                            .accessibilityLabel("Padding")
                        Text("\(Int((settings.prefs.backdropPadding * 100).rounded()))%")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 36, alignment: .trailing)
                    }
                }
            }

            Section("Preview") {
                FramePreview(prefs: settings.prefs)
            }
        }
        .formStyle(.grouped)
    }
}

private struct GeneralSettings: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Picker(selection: $settings.prefs.sizing) {
                ForEach(SizingMode.allCases) { Text($0.title).tag($0) }
            } label: {
                Text("Window size")
                Text("True to Life matches the device's physical size on your display. Pixel Perfect shows one device pixel per screen pixel.")
            }
            .pickerStyle(.radioGroup)

            Toggle("Open a window when a device connects", isOn: $settings.prefs.autoOpenDevices)
            Toggle("Play device audio on this Mac", isOn: $settings.prefs.playAudio)
        }
        .formStyle(.grouped)
    }
}

/// A save location with a button to change it and one to go back to the default.
private struct FolderRow: View {
    let title: String
    @Binding var folder: String?
    let current: URL

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 8) {
                Text(FileManager.default.displayName(atPath: current.path))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(current.path)
                if folder != nil {
                    Button("Reset") { folder = nil }
                }
                Button("Choose…", action: choose)
            }
        }
    }

    private func choose() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.directoryURL = current
        panel.prompt = "Choose"
        if panel.runModal() == .OK, let url = panel.url { folder = url.path }
    }
}

private struct Swatch: View {
    let name: String
    let fill: AnyShapeStyle
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(fill)
                .overlay(Circle().strokeBorder(.primary.opacity(0.15), lineWidth: 1))
                .padding(3)
                .overlay(Circle().strokeBorder(selected ? Color.accentColor : .clear, lineWidth: 2))
                .frame(width: 26, height: 26)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Renders the current frame style around a sample screen, exactly as exports will look.
struct FramePreview: View {
    let prefs: Preferences
    @State private var renderer = FrameRenderer()

    private static let sampleScreen: CIImage = {
        let size = CGSize(width: 1179, height: 2556)
        let gradient = CIFilter(name: "CILinearGradient", parameters: [
            "inputPoint0": CIVector(x: 0, y: 0),
            "inputPoint1": CIVector(x: size.width, y: size.height),
            "inputColor0": CIColor(red: 0.12, green: 0.14, blue: 0.22),
            "inputColor1": CIColor(red: 0.42, green: 0.45, blue: 0.62)
        ])?.outputImage ?? CIImage(color: .gray)
        return gradient.cropped(to: CGRect(origin: .zero, size: size))
    }()

    var body: some View {
        let screen = Self.sampleScreen
        let layout = DeviceLayout(screenPixels: screen.extent.size, flip: prefs.flipLandscape)
        let canvas = FrameRenderer.canvasSize(layout: layout, prefs: prefs, maxLongEdge: 900)
        let image = renderer.cgImage(renderer.render(screen: screen, layout: layout, prefs: prefs, canvas: canvas), size: canvas)

        Group {
            if let image {
                Image(decorative: image, scale: 1).resizable().scaledToFit()
            }
        }
        .frame(height: 240)
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(Color.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }
}
