import Foundation

/// Preferences as JSON in the app's user defaults.
struct UserDefaultsPreferencesStore: PreferencesStore {
    var defaults: UserDefaults = .standard
    var key = "preferences.v2"

    func load() -> Preferences? {
        guard let data = defaults.data(forKey: key),
              let record = try? JSONDecoder().decode(PreferencesRecord.self, from: data) else { return nil }
        return record.preferences
    }

    func save(_ preferences: Preferences) {
        guard let data = try? JSONEncoder().encode(PreferencesRecord(preferences)) else { return }
        defaults.set(data, forKey: key)
    }
}
