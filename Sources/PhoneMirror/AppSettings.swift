import AppKit
import Observation
import SwiftUI

/// The only look choice: a dark frame, a light frame, or the bare screen.
enum FrameStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case dark, light, none
    var id: Self { self }

    var title: String {
        switch self {
        case .dark: "Dark"
        case .light: "Light"
        case .none: "None"
        }
    }

    var color: RGBA? {
        switch self {
        case .dark: RGBA(hex: 0x2E2E30)
        case .light: RGBA(hex: 0xE4E2DD)
        case .none: nil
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

/// Everything the user can choose. Deliberately small.
struct Preferences: Codable, Equatable, Sendable {
    var frame: FrameStyle = .dark
    /// iOS doesn't report which way the device is turned in landscape.
    var flipLandscape = false
    var playAudio = true

    var showBezel: Bool { frame != .none }
    var bezelColor: RGBA { frame.color ?? .black }

    // Captures look exactly like the window: the device on a transparent background.
    var screenshotDirectory: URL { FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask)[0] }
    var recordingDirectory: URL { FileManager.default.urls(for: .moviesDirectory, in: .userDomainMask)[0] }
}

@MainActor @Observable
final class AppSettings {
    private static let key = "preferences.v2"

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
