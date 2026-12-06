import Foundation
import PeekGlassDomain

/// Preferences as JSON in the app's user defaults.
public struct UserDefaultsPreferencesStore: PreferencesStore {
    public init() {}

    var defaults: UserDefaults = .standard
    var key = "preferences.v2"

    public func load() -> Preferences? {
        guard let data = defaults.data(forKey: key),
              let record = try? JSONDecoder().decode(PreferencesRecord.self, from: data) else { return nil }
        return record.preferences
    }

    public func save(_ preferences: Preferences) {
        guard let data = try? JSONEncoder().encode(PreferencesRecord(preferences)) else { return }
        defaults.set(data, forKey: key)
    }
}
