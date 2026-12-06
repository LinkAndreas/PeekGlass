import Foundation
import PeekGlassDomain

/// Demo mode's preferences: read from JSON given at launch (in the stored format) and never
/// saved, so a demo can't change the preferences of the real app.
public struct DemoPreferencesStore: PreferencesStore {
    private let json: String?

    /// - Parameter json: preferences in the stored format, e.g.
    ///   `{"frame":"titanium","captureStyle":{"background":{"kind":"gradient","preset":"sunset"}}}`;
    ///   `nil` for the defaults.
    public init(json: String?) {
        self.json = json
    }

    public func load() -> Preferences? {
        guard let data = json?.data(using: .utf8),
              let record = try? JSONDecoder().decode(PreferencesRecord.self, from: data) else { return nil }
        return record.preferences
    }

    public func save(_ preferences: Preferences) {}
}
