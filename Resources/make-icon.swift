import AppKit
let size = 1024
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext
// Standard macOS icon plate: 824 pt square, centred, continuous-looking corners.
let plate = CGRect(x: 100, y: 100, width: 824, height: 824)
let platePath = CGPath(roundedRect: plate, cornerWidth: 185, cornerHeight: 185, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: CGColor(gray: 0, alpha: 0.3))
ctx.addPath(platePath); ctx.setFillColor(CGColor(gray: 0, alpha: 1)); ctx.fillPath()
ctx.restoreGState()
ctx.saveGState()
ctx.addPath(platePath); ctx.clip()
let colors = [CGColor(srgbRed: 0.37, green: 0.36, blue: 0.90, alpha: 1), CGColor(srgbRed: 0.04, green: 0.52, blue: 1, alpha: 1)] as CFArray
let gradient = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: colors, locations: [0, 1])!
ctx.drawLinearGradient(gradient, start: CGPoint(x: plate.minX, y: plate.maxY), end: CGPoint(x: plate.maxX, y: plate.minY), options: [])
ctx.restoreGState()
// Phone: dark bezel, lighter screen, Dynamic Island.
let body = CGRect(x: 362, y: 222, width: 300, height: 580)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 30, color: CGColor(gray: 0, alpha: 0.35))
ctx.addPath(CGPath(roundedRect: body, cornerWidth: 62, cornerHeight: 62, transform: nil))
ctx.setFillColor(CGColor(srgbRed: 0.11, green: 0.11, blue: 0.12, alpha: 1)); ctx.fillPath()
ctx.restoreGState()
let screen = body.insetBy(dx: 16, dy: 16)
ctx.saveGState()
ctx.addPath(CGPath(roundedRect: screen, cornerWidth: 46, cornerHeight: 46, transform: nil)); ctx.clip()
let sc = [CGColor(srgbRed: 0.95, green: 0.97, blue: 1, alpha: 1), CGColor(srgbRed: 0.72, green: 0.83, blue: 1, alpha: 1)] as CFArray
ctx.drawLinearGradient(CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB), colors: sc, locations: [0, 1])!,
                       start: CGPoint(x: screen.minX, y: screen.maxY), end: CGPoint(x: screen.maxX, y: screen.minY), options: [])
ctx.restoreGState()
let island = CGRect(x: body.midX - 44, y: screen.maxY - 44, width: 88, height: 26)
ctx.addPath(CGPath(roundedRect: island, cornerWidth: 13, cornerHeight: 13, transform: nil))
ctx.setFillColor(CGColor(gray: 0.05, alpha: 1)); ctx.fillPath()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "icon_1024.png"))
