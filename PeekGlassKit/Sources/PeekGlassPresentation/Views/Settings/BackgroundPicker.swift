import SwiftUI
import PeekGlassDomain

/// A background in two steps: its kind first (none, color, gradient or picture), then only
/// that kind's choices, instead of every swatch at once. Each kind remembers what it had, so
/// switching back and forth loses nothing. Hovering a swatch reports it, so a preview can show
/// it before it is chosen.
struct BackgroundPicker: View {
    let title: String
    let description: String
    @Binding var background: CaptureBackground
    /// What no background means here: transparent for captures, black for full screen.
    var none = BackgroundNone.transparent
    /// The color last picked here, offered again when Color is chosen once more.
    @Binding var lastColor: RGBA
    /// The background under the pointer, for previews.
    @Binding var hovered: CaptureBackground?

    @State private var lastGradient = BackgroundPreset.sunset
    @State private var lastPicture: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SettingsRowHeader(title: title, detail: description)
            Picker(title, selection: kind) {
                ForEach(BackgroundKind.allCases) { kind in
                    Text(kind.title(none: none)).tag(kind)
                }
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .fixedSize()
            switch BackgroundKind(background) {
            case .none:
                EmptyView()
            case .color:
                SolidSwatchGrid(background: $background, lastColor: $lastColor, hovered: $hovered)
            case .gradient:
                GradientSwatchGrid(background: $background, hovered: $hovered)
            case .picture:
                PictureChooser(background: $background)
            }
        }
        .animation(.snappy(duration: 0.2), value: BackgroundKind(background))
        .onAppear { remember(background) }
        .onChange(of: background) { remember(background) }
    }

    /// Switching kinds picks what that kind had last; a picture is asked for if there is none yet.
    private var kind: Binding<BackgroundKind> {
        Binding {
            BackgroundKind(background)
        } set: { kind in
            ColorPanel.shared.stopEditing()
            hovered = nil
            switch kind {
            case .none: background = .none
            case .color: background = .color(lastColor)
            case .gradient: background = .gradient(lastGradient)
            case .picture:
                if let url = lastPicture ?? ImagePanel.choose() { background = .image(url) }
            }
        }
    }

    private func remember(_ background: CaptureBackground) {
        switch background {
        case .gradient(let preset): lastGradient = preset
        case .image(let url): lastPicture = url
        case .color(let rgba): if lastColor != rgba { lastColor = rgba }
        case .none: break
        }
    }
}
