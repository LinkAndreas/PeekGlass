import AppKit
import ShowGlassDomain

/// The Mac's Colors window, opened straight from a color swatch. It reports each change while
/// the user drags; opening it for another swatch hands it over.
@MainActor
final class ColorPanel: NSObject {
    static let shared = ColorPanel()

    private var onChange: ((RGBA) -> Void)?

    func edit(_ color: RGBA, onChange: @escaping (RGBA) -> Void) {
        let panel = NSColorPanel.shared
        self.onChange = nil
        panel.showsAlpha = false
        panel.isContinuous = true
        panel.color = NSColor(srgbRed: color.red, green: color.green, blue: color.blue, alpha: 1)
        self.onChange = onChange
        panel.setTarget(self)
        panel.setAction(#selector(colorChanged(_:)))
        panel.orderFront(nil)
    }

    /// Stops reporting changes, for when another choice replaces the color being edited.
    func stopEditing() {
        onChange = nil
    }

    @objc private func colorChanged(_ panel: NSColorPanel) {
        guard let color = panel.color.usingColorSpace(.sRGB) else { return }
        onChange?(RGBA(red: color.redComponent, green: color.greenComponent, blue: color.blueComponent))
    }
}
