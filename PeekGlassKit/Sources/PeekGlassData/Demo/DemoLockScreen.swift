import AppKit

/// The lock screen scene: a warm wallpaper, the date and 9:41, a row of widgets under the clock,
/// a song playing, and the flashlight and camera buttons.
enum DemoLockScreen {
    static func draw(on canvas: DemoCanvas, date: Date) {
        let w = canvas.width, h = canvas.height, u = canvas.unit, midX = w / 2

        canvas.fillLinear([canvas.color(0xFFA474), canvas.color(0xE04E72), canvas.color(0x4B2A6E)],
                          from: CGPoint(x: 0.1, y: 0), to: CGPoint(x: 0.9, y: 1), locations: [0, 0.48, 1])
        canvas.glow(CGColor(gray: 1, alpha: 0.3), at: CGPoint(x: w * 0.28, y: h * 0.18), radius: max(w, h) * 0.55)
        canvas.glow(canvas.color(0xFFD08A, alpha: 0.45), at: CGPoint(x: w * 0.85, y: h * 0.62), radius: max(w, h) * 0.4)
        canvas.statusBar(time: nil)

        // The date, the clock and the widgets under it.
        let top = canvas.isPhone ? h * 0.115 : h * 0.1
        canvas.text(dateLine(for: date), size: u * 5.4, weight: .semibold, rounded: true,
                    color: CGColor(gray: 1, alpha: 0.9), x: midX, baseline: top + u * 5, alignment: .center)
        canvas.text("9:41", size: u * 27, weight: .bold, rounded: true, color: CGColor(gray: 1, alpha: 0.96),
                    x: midX, baseline: top + u * 30, alignment: .center)
        widgets(on: canvas, top: top + u * 37)

        // Now playing, at the bottom, where notifications gather.
        let cardWidth = u * 92, cardHeight = u * 40
        let bottom = h - (canvas.isPhone ? u * 33 : u * 30)
        nowPlaying(on: canvas, in: CGRect(x: midX - cardWidth / 2, y: bottom - cardHeight, width: cardWidth, height: cardHeight))

        // Flashlight and camera.
        let buttonRadius = u * 7.2, buttonY = h - u * 15
        for (name, x) in [("flashlight.off.fill", midX - u * 34), ("camera.fill", midX + u * 34)] {
            canvas.fillCircle(center: CGPoint(x: x, y: buttonY), radius: buttonRadius, CGColor(gray: 0, alpha: 0.22))
            canvas.symbol(name, size: u * 6, colors: [.white], center: CGPoint(x: x, y: buttonY))
        }
        canvas.homeIndicator()
    }

    /// "Monday, September 14" in the reader's language, without the year.
    private static func dateLine(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("EEEEMMMMd")
        return formatter.string(from: date)
    }

    /// Three round widgets: weather, activity and battery.
    private static func widgets(on canvas: DemoCanvas, top: CGFloat) {
        let u = canvas.unit, radius = u * 7.6, gap = u * 20, midX = canvas.width / 2, y = top + radius
        let white = CGColor(gray: 1, alpha: 0.95)
        for (index, x) in [midX - gap, midX, midX + gap].enumerated() {
            let center = CGPoint(x: x, y: y)
            canvas.fillCircle(center: center, radius: radius, CGColor(gray: 1, alpha: 0.2))
            switch index {
            case 0:
                canvas.symbol("sun.max.fill", size: u * 4.2, colors: [.white], center: CGPoint(x: x, y: y - u * 2.2))
                canvas.text("22°", size: u * 4, weight: .semibold, rounded: true, color: white,
                            x: x + u * 0.5, baseline: y + u * 4.4, alignment: .center)
            case 1:
                canvas.ring(center: center, radius: radius * 0.72, lineWidth: u * 1.5, fraction: 0.78, white)
                canvas.ring(center: center, radius: radius * 0.42, lineWidth: u * 1.5, fraction: 0.55, white)
            default:
                canvas.ring(center: center, radius: radius * 0.78, lineWidth: u * 1.2, fraction: 0.87, white)
                canvas.text("87", size: u * 4.6, weight: .semibold, rounded: true, color: white,
                            x: x, baseline: y + u * 1.6, alignment: .center, monospacedDigits: true)
            }
        }
    }

    /// The now-playing card: artwork, title and artist, progress and the playback buttons.
    private static func nowPlaying(on canvas: DemoCanvas, in card: CGRect) {
        let u = canvas.unit
        canvas.frosted(card, radius: u * 8, dark: true)
        let padding = u * 5.5

        let art = CGRect(x: card.minX + padding, y: card.minY + padding, width: u * 13, height: u * 13)
        canvas.fillLinear([canvas.color(0x2EC5CE), canvas.color(0x3A5BD9), canvas.color(0x8A3FD1)],
                          in: art, radius: u * 2.6, locations: [0, 0.55, 1])
        canvas.glow(CGColor(gray: 1, alpha: 0.5), at: CGPoint(x: art.minX + art.width * 0.32, y: art.minY + art.height * 0.3),
                    radius: art.width * 0.45)

        let textX = art.maxX + u * 4
        canvas.text("Golden Hour", size: u * 4.4, weight: .semibold, x: textX, baseline: art.minY + u * 5.6)
        canvas.text("Mira Vale", size: u * 4.1, color: CGColor(gray: 1, alpha: 0.62), x: textX, baseline: art.minY + u * 11)
        canvas.symbol("airplayaudio", size: u * 5, weight: .regular, colors: [NSColor(white: 1, alpha: 0.7)],
                      center: CGPoint(x: card.maxX - padding - u * 2.4, y: art.midY))

        // Progress.
        let barY = art.maxY + u * 6, barWidth = card.width - padding * 2
        let bar = CGRect(x: card.minX + padding, y: barY, width: barWidth, height: u * 1.3)
        canvas.fill(bar, radius: bar.height / 2, CGColor(gray: 1, alpha: 0.25))
        canvas.fill(CGRect(x: bar.minX, y: bar.minY, width: barWidth * 0.36, height: bar.height), radius: bar.height / 2,
                    CGColor(gray: 1, alpha: 0.85))
        let timeColor = CGColor(gray: 1, alpha: 0.55)
        canvas.text("1:12", size: u * 3, weight: .medium, color: timeColor, x: bar.minX, baseline: barY + u * 5.4,
                    monospacedDigits: true)
        canvas.text("-2:09", size: u * 3, weight: .medium, color: timeColor, x: bar.maxX, baseline: barY + u * 5.4,
                    alignment: .right, monospacedDigits: true)

        // Back, pause, forward.
        let controlsY = card.maxY - u * 7.5
        for (name, offset, size) in [("backward.fill", -u * 20, u * 6.4), ("pause.fill", 0, u * 7.6), ("forward.fill", u * 20, u * 6.4)] {
            canvas.symbol(name, size: size, colors: [.white], center: CGPoint(x: card.midX + offset, y: controlsY))
        }
    }
}
