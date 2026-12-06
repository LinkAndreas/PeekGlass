import AppKit
import Observation
import SwiftUI

enum BackdropStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case transparent, solid, gradient
    var id: Self { self }
    var title: String {
        switch self {
        case .transparent: "None"
        case .solid: "Solid"
        case .gradient: "Gradient"
        }
    }
}

enum CaptureStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case framed, raw
    var id: Self { self }
    var title: String { self == .framed ? "With bezel & backdrop" : "Raw screen" }
}

enum SizingMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case fit, trueToLife, pixelPerfect
    var id: Self { self }
    var title: String {
        switch self {
        case .fit: "Keep Window Size"
        case .trueToLife: "True to Life"
        case .pixelPerfect: "Pixel Perfect"
        }
    }
}

struct RGBA: Codable, Equatable, Hashable, Sendable {
    var red: Double, green: Double, blue: Double, alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red; self.green = green; self.blue = blue; self.alpha = alpha
    }

    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }

    init(_ color: Color) {
        let ns = NSColor(color).usingColorSpace(.sRGB) ?? .black
        self.init(red: ns.redComponent, green: ns.greenComponent, blue: ns.blueComponent, alpha: ns.alphaComponent)
    }

    static let black = RGBA(red: 0, green: 0, blue: 0)
    static let white = RGBA(red: 1, green: 1, blue: 1)

    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha) }
    var cgColor: CGColor { CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }

    func mixed(with other: RGBA, _ t: Double) -> RGBA {
        RGBA(red: red + (other.red - red) * t, green: green + (other.green - green) * t,
             blue: blue + (other.blue - blue) * t, alpha: alpha)
    }

    var luminance: Double { 0.2126 * red + 0.7152 * green + 0.0722 * blue }

    /// Subtle polished outer edge: a little lighter on dark frames, a little darker on light ones.
    var edge: RGBA { luminance > 0.55 ? mixed(with: .black, 0.12) : mixed(with: .white, 0.14) }
    var shade: RGBA { mixed(with: .black, 0.18) }
}

struct BezelPreset: Identifiable {
    let name: String
    let color: RGBA
    var id: String { name }

    static let all: [BezelPreset] = [
        .init(name: "Black Titanium", color: RGBA(hex: 0x2E2E30)),
        .init(name: "Space Black", color: RGBA(hex: 0x1C1C1E)),
        .init(name: "Natural Titanium", color: RGBA(hex: 0x8F8A81)),
        .init(name: "White Titanium", color: RGBA(hex: 0xE4E2DD)),
        .init(name: "Desert Titanium", color: RGBA(hex: 0xBFA48F)),
        .init(name: "Silver", color: RGBA(hex: 0xD7D9DB)),
        .init(name: "Gold", color: RGBA(hex: 0xE8D3B4)),
        .init(name: "Deep Blue", color: RGBA(hex: 0x2F3D5C)),
        .init(name: "Cosmic Orange", color: RGBA(hex: 0xD97B3F)),
        .init(name: "Sage", color: RGBA(hex: 0x9DAE96)),
        .init(name: "Pink", color: RGBA(hex: 0xF2C9D2)),
        .init(name: "Product Red", color: RGBA(hex: 0xB0182B))
    ]
}

struct BackdropPreset: Identifiable {
    let name: String
    let first: RGBA
    let second: RGBA
    var id: String { name }

    static let all: [BackdropPreset] = [
        .init(name: "Indigo", first: RGBA(hex: 0x5E5CE6), second: RGBA(hex: 0x0A84FF)),
        .init(name: "Sunset", first: RGBA(hex: 0xFF9F0A), second: RGBA(hex: 0xFF375F)),
        .init(name: "Mint", first: RGBA(hex: 0x30D158), second: RGBA(hex: 0x64D2FF)),
        .init(name: "Graphite", first: RGBA(hex: 0x3A3A3C), second: RGBA(hex: 0x111113)),
        .init(name: "Paper", first: RGBA(hex: 0xF5F5F7), second: RGBA(hex: 0xD9DCE1)),
        .init(name: "Lavender", first: RGBA(hex: 0xBF5AF2), second: RGBA(hex: 0xFFD3E8))
    ]
}

struct Preferences: Codable, Equatable, Sendable {
    // Device
    var showBezel = true
    var bezelColor = BezelPreset.all[0].color
    var flipLandscape = false
    // Capture
    var screenshotStyle: CaptureStyle = .framed
    var recordingStyle: CaptureStyle = .framed
    var copyScreenshots = true
    var recordAudio = true
    var backdrop: BackdropStyle = .gradient
    var backdropColor1 = BackdropPreset.all[0].first
    var backdropColor2 = BackdropPreset.all[0].second
    var backdropPadding: Double = 0.12
    /// Custom save folders; nil means Desktop for screenshots and Movies for recordings.
    var screenshotFolder: String?
    var recordingFolder: String?
    // General
    var sizing: SizingMode = .fit
    var autoOpenDevices = true
    var playAudio = true

    var screenshotDirectory: URL { Self.directory(screenshotFolder, default: .desktopDirectory) }
    var recordingDirectory: URL { Self.directory(recordingFolder, default: .moviesDirectory) }

    private static func directory(_ custom: String?, default kind: FileManager.SearchPathDirectory) -> URL {
        var isDirectory: ObjCBool = false
        if let custom, FileManager.default.fileExists(atPath: custom, isDirectory: &isDirectory), isDirectory.boolValue {
            return URL(fileURLWithPath: custom, isDirectory: true)
        }
        return FileManager.default.urls(for: kind, in: .userDomainMask)[0]
    }

    /// Render-only: untouched screen pixels, no frame or rounding.
    var isRaw = false
    var rawVariant: Preferences {
        var copy = self
        copy.isRaw = true
        return copy
    }
}

@MainActor @Observable
final class AppSettings {
    private static let key = "preferences.v1"

    var prefs: Preferences {
        didSet {
            guard prefs != oldValue, let data = try? JSONEncoder().encode(prefs) else { return }
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let stored = try? JSONDecoder().decode(Preferences.self, from: data) {
            prefs = stored
        } else {
            prefs = Preferences()
        }
    }
}

extension Binding where Value == RGBA {
    var asColor: Binding<Color> {
        Binding<Color>(get: { wrappedValue.color }, set: { wrappedValue = RGBA($0) })
    }
}
