import AppKit

/// The landscape scene: a film of mountains at sunset playing full screen, with the player's
/// controls showing. Drawn on its side, so the window shows the Dynamic Island or notch at one end.
enum DemoVideoScreen {
    static func draw(on canvas: DemoCanvas) {
        let w = canvas.width, h = canvas.height, u = canvas.shortSide / 100

        // Sky and sun.
        canvas.fillLinear([canvas.color(0x2B2A6B), canvas.color(0xC2508A), canvas.color(0xFF9A5C), canvas.color(0xFFD28A)],
                          from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 0.72), locations: [0, 0.45, 0.78, 1])
        // Off to the side, clear of the player buttons in the middle.
        let sun = CGPoint(x: w * 0.27, y: h * 0.5)
        canvas.glow(canvas.color(0xFFE3A3, alpha: 0.9), at: sun, radius: h * 0.55)
        canvas.fillCircle(center: sun, radius: h * 0.09, canvas.color(0xFFF1CF))

        // Ridges, from far (pale) to near (dark), and the lake.
        let ridges: [(base: CGFloat, height: CGFloat, color: UInt32, seed: CGFloat)] = [
            (0.62, 0.2, 0x9B4F86, 0.3),
            (0.7, 0.2, 0x6A3570, 1.7),
            (0.8, 0.18, 0x3E2152, 3.1),
        ]
        for ridge in ridges {
            ridgePath(on: canvas, base: h * ridge.base, peak: h * ridge.height, seed: ridge.seed)
            canvas.context.setFillColor(canvas.color(ridge.color))
            canvas.context.fillPath()
        }
        canvas.fillLinear([canvas.color(0x2A1840), canvas.color(0x120A1E)],
                          in: CGRect(x: 0, y: h * 0.86, width: w, height: h * 0.14),
                          from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 1))
        canvas.glow(canvas.color(0xFFC98A, alpha: 0.35), at: CGPoint(x: sun.x, y: h * 0.9), radius: h * 0.16)

        // The player's controls: shade at the bottom, the buttons in the middle, the timeline.
        canvas.fillLinear([CGColor(gray: 0, alpha: 0), CGColor(gray: 0, alpha: 0.55)],
                          in: CGRect(x: 0, y: h * 0.6, width: w, height: h * 0.4),
                          from: CGPoint(x: 0.5, y: 0), to: CGPoint(x: 0.5, y: 1))
        let midY = h * 0.5
        for (name, offset, radius) in [("gobackward.10", -u * 30, u * 9), ("pause.fill", 0, u * 11), ("goforward.10", u * 30, u * 9)] {
            let center = CGPoint(x: w / 2 + offset, y: midY)
            canvas.fillCircle(center: center, radius: radius, CGColor(gray: 0, alpha: 0.3))
            canvas.symbol(name, size: radius * 0.8, colors: [.white], center: center)
        }
        // Clear of the rounded corners and of the island at either end.
        let barLeft = w * 0.1, barRight = w * 0.9, barY = h * 0.86
        let bar = CGRect(x: barLeft, y: barY, width: barRight - barLeft, height: u * 1.6)
        canvas.fill(bar, radius: bar.height / 2, CGColor(gray: 1, alpha: 0.3))
        canvas.fill(CGRect(x: bar.minX, y: bar.minY, width: bar.width * 0.42, height: bar.height), radius: bar.height / 2,
                    CGColor(gray: 1, alpha: 0.95))
        canvas.fillCircle(center: CGPoint(x: bar.minX + bar.width * 0.42, y: bar.midY), radius: u * 2.2, CGColor(gray: 1, alpha: 1))
        let timeColor = CGColor(gray: 1, alpha: 0.75)
        canvas.text("12:48", size: u * 3.6, weight: .semibold, color: timeColor, x: bar.minX, baseline: barY - u * 2.6,
                    monospacedDigits: true)
        canvas.text("-17:36", size: u * 3.6, weight: .semibold, color: timeColor, x: bar.maxX, baseline: barY - u * 2.6,
                    alignment: .right, monospacedDigits: true)
        canvas.homeIndicator()
    }

    /// A mountain ridge along the width of the canvas: a few overlapping waves above `base`,
    /// peaking up to `peak` higher, closed along the bottom.
    private static func ridgePath(on canvas: DemoCanvas, base: CGFloat, peak: CGFloat, seed: CGFloat) {
        let w = canvas.width, h = canvas.height, steps = 160
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        for step in 0...steps {
            let x = w * CGFloat(step) / CGFloat(steps), t = CGFloat(step) / CGFloat(steps) * .pi * 2
            let wave = 0.5 * sin(t * 1.3 + seed) + 0.3 * sin(t * 3.1 + seed * 2) + 0.2 * sin(t * 7.3 + seed * 3)
            let y = base - peak * (0.5 + 0.5 * wave)
            path.addLine(to: CGPoint(x: x, y: h - y))
        }
        path.addLine(to: CGPoint(x: w, y: 0))
        path.closeSubpath()
        canvas.context.addPath(path)
    }
}
