import AppKit

/// The Home Screen scene: two widgets, a page of made-up apps with large icons and no names (as
/// with the Large icon setting), and the Dock. The apps are generic symbols, not real apps'.
enum DemoHomeScreen {
    /// An app icon: an SF Symbol in white on a two-color gradient.
    private struct Icon {
        let symbol: String
        let colors: (UInt32, UInt32)
    }

    private static let page: [Icon] = [
        Icon(symbol: "camera.fill", colors: (0x8E9AAF, 0x4A5468)),
        Icon(symbol: "photo.on.rectangle.angled", colors: (0xFFD36E, 0xFF7A59)),
        Icon(symbol: "map.fill", colors: (0x7EE08A, 0x2FA36B)),
        Icon(symbol: "cloud.sun.fill", colors: (0x6CC4FF, 0x2F6BFF)),
        Icon(symbol: "music.note", colors: (0xFF6F91, 0xE0245E)),
        Icon(symbol: "book.fill", colors: (0xFFB347, 0xF2762C)),
        Icon(symbol: "figure.run", colors: (0xB7F25C, 0x37C46B)),
        Icon(symbol: "gamecontroller.fill", colors: (0xA78BFA, 0x6D3FE0)),
        Icon(symbol: "note.text", colors: (0xFFE27A, 0xF5B82E)),
        Icon(symbol: "headphones", colors: (0x5EE7DF, 0x2AA7C9)),
        Icon(symbol: "heart.fill", colors: (0xFFFFFF, 0xF1F1F4)),
        Icon(symbol: "leaf.fill", colors: (0x9BE7A0, 0x3E9E6B)),
        Icon(symbol: "paintpalette.fill", colors: (0xFF9AD5, 0xB25CF0)),
        Icon(symbol: "airplane", colors: (0x7FD3FF, 0x3A8DF0)),
        Icon(symbol: "film.fill", colors: (0x4A4A55, 0x1C1C22)),
        Icon(symbol: "gearshape.fill", colors: (0xB9BCC4, 0x7C808A)),
        // Four more, so a tablet's five columns repeat none.
        Icon(symbol: "clock.fill", colors: (0x4A4A55, 0x1C1C22)),
        Icon(symbol: "cart.fill", colors: (0xFFB347, 0xFF6A3D)),
        Icon(symbol: "mic.fill", colors: (0xFF6F91, 0xD7264F)),
        Icon(symbol: "graduationcap.fill", colors: (0x6CC4FF, 0x4157E8)),
    ]

    private static let dock: [Icon] = [
        Icon(symbol: "phone.fill", colors: (0x7DF08B, 0x27BE4B)),
        Icon(symbol: "safari", colors: (0x7FD3FF, 0x2F7BFF)),
        Icon(symbol: "message.fill", colors: (0x7DF08B, 0x27BE4B)),
        Icon(symbol: "envelope.fill", colors: (0x6CC4FF, 0x1F6FF2)),
    ]

    static func draw(on canvas: DemoCanvas, date: Date) {
        let w = canvas.width, h = canvas.height, u = canvas.unit

        canvas.fillLinear([canvas.color(0x2E3A8C), canvas.color(0x6A3FB5), canvas.color(0xE0638E)],
                          from: CGPoint(x: 0.2, y: 0), to: CGPoint(x: 0.8, y: 1), locations: [0, 0.55, 1])
        canvas.glow(canvas.color(0x7FD3FF, alpha: 0.45), at: CGPoint(x: w * 0.15, y: h * 0.2), radius: max(w, h) * 0.5)
        canvas.glow(canvas.color(0xFFB38A, alpha: 0.5), at: CGPoint(x: w * 0.9, y: h * 0.85), radius: max(w, h) * 0.45)
        canvas.statusBar(time: "9:41")

        // The grid: four columns on a phone, five on a tablet, centered, with the icons' size
        // following from the width.
        let columns = canvas.isPhone ? 4 : 5
        let pitchX = canvas.isPhone ? u * 23 : w * 0.16
        let icon = pitchX * (canvas.isPhone ? 0.76 : 0.6), pitchY = canvas.isPhone ? pitchX : pitchX * 0.92
        let gridWidth = pitchX * CGFloat(columns - 1) + icon
        let left = (w - gridWidth) / 2
        let top = canvas.isPhone ? h * 0.11 : h * 0.07

        // Two widgets, each two icons wide and two high.
        let widgetWidth = pitchX + icon, widgetHeight = pitchY + icon
        weather(on: canvas, in: CGRect(x: left, y: top, width: widgetWidth, height: widgetHeight))
        calendar(on: canvas, in: CGRect(x: left + pitchX * 2, y: top, width: widgetWidth, height: widgetHeight), date: date)

        let rows = 4
        let gridTop = top + pitchY * 2
        let icons = (0..<(rows * columns)).map { page[$0 % page.count] }
        for (index, item) in icons.enumerated() {
            let row = index / columns, column = index % columns
            appIcon(item, on: canvas, in: CGRect(x: left + CGFloat(column) * pitchX, y: gridTop + CGFloat(row) * pitchY,
                                                 width: icon, height: icon))
        }

        // Search, then the Dock.
        let dockPadding = icon * 0.3, dockHeight = icon + dockPadding * 2
        let dockWidth = canvas.isPhone ? w - u * 6 : icon * 4 + dockPadding * 5
        let dockRect = CGRect(x: (w - dockWidth) / 2, y: h - dockHeight - (canvas.isPhone ? u * 3 : u * 6),
                              width: dockWidth, height: dockHeight)
        let search = CGRect(x: w / 2 - u * 9, y: dockRect.minY - u * 10, width: u * 18, height: u * 6.6)
        canvas.fill(search, radius: search.height / 2, CGColor(gray: 1, alpha: 0.24))
        canvas.symbol("magnifyingglass", size: u * 3.4, colors: [.white], center: CGPoint(x: search.midX, y: search.midY))
        canvas.frosted(dockRect, radius: icon * 0.5)
        let dockPitch = (dockWidth - dockPadding * 2 - icon) / CGFloat(dock.count - 1)
        for (index, item) in dock.enumerated() {
            appIcon(item, on: canvas, in: CGRect(x: dockRect.minX + dockPadding + CGFloat(index) * dockPitch,
                                                 y: dockRect.midY - icon / 2, width: icon, height: icon))
        }
        canvas.homeIndicator()
    }

    private static func appIcon(_ icon: Icon, on canvas: DemoCanvas, in rect: CGRect) {
        canvas.fillLinear([canvas.color(icon.colors.0), canvas.color(icon.colors.1)], in: rect,
                          radius: rect.width * 0.225, from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 1))
        // White icons get a colored symbol, the rest a white one.
        let isLight = icon.colors.0 == 0xFFFFFF
        canvas.symbol(icon.symbol, size: rect.width * 0.42, colors: [isLight ? NSColor(srgbRed: 1, green: 0.22, blue: 0.37, alpha: 1) : .white],
                      center: CGPoint(x: rect.midX, y: rect.midY))
    }

    private static func weather(on canvas: DemoCanvas, in rect: CGRect) {
        // Measured in fortieths of the widget, so its contents scale with it.
        let u = rect.width / 40.5, padding = u * 4.4
        canvas.fillLinear([canvas.color(0x4FA8FF), canvas.color(0x2163D8)], in: rect, radius: u * 6,
                          from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 1))
        canvas.text("22°", size: u * 11, weight: .regular, color: CGColor(gray: 1, alpha: 1),
                    x: rect.minX + padding - u * 0.4, baseline: rect.minY + padding + u * 9)
        canvas.symbol("sun.max.fill", size: u * 5.2, colors: [NSColor(srgbRed: 1, green: 0.84, blue: 0.3, alpha: 1)],
                      center: CGPoint(x: rect.minX + padding + u * 2.6, y: rect.maxY - padding - u * 9))
        canvas.text("24° · 14°", size: u * 3.6, weight: .medium, color: CGColor(gray: 1, alpha: 0.85),
                    x: rect.minX + padding, baseline: rect.maxY - padding - u * 0.6)
    }

    private static func calendar(on canvas: DemoCanvas, in rect: CGRect, date: Date) {
        // Measured in fortieths of the widget, so its contents scale with it.
        let u = rect.width / 40.5, padding = u * 4.4
        canvas.fill(rect, radius: u * 6, CGColor(gray: 1, alpha: 0.96))
        let weekday = DateFormatter()
        weekday.setLocalizedDateFormatFromTemplate("EEE")
        let day = Calendar(identifier: .gregorian).component(.day, from: date)
        canvas.text(weekday.string(from: date).uppercased(), size: u * 3.6, weight: .semibold,
                    color: canvas.color(0xFF3B30), x: rect.minX + padding, baseline: rect.minY + padding + u * 3)
        canvas.text("\(day)", size: u * 10, weight: .light, color: canvas.color(0x1C1C1E),
                    x: rect.minX + padding - u * 0.4, baseline: rect.minY + padding + u * 13)
        // Two events, as colored bars with their times.
        for (index, (color, time)) in [(UInt32(0x34C759), "10:00"), (0x5E5CE6, "14:30")].enumerated() {
            let y = rect.maxY - padding - u * 12 + CGFloat(index) * u * 6.6
            canvas.fill(CGRect(x: rect.minX + padding, y: y, width: u * 1, height: u * 5), radius: u * 0.5, canvas.color(color))
            canvas.fill(CGRect(x: rect.minX + padding + u * 2.4, y: y + u * 0.6, width: rect.width * 0.44, height: u * 1.6),
                        radius: u * 0.8, canvas.color(0x1C1C1E, alpha: 0.75))
            canvas.text(time, size: u * 2.8, weight: .medium, color: canvas.color(0x8E8E93), x: rect.minX + padding + u * 2.4,
                        baseline: y + u * 5, monospacedDigits: true)
        }
    }
}
