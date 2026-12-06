import Foundation

/// Preferences as JSON in the app's user defaults.
struct UserDefaultsPreferencesStore: PreferencesStore {
    var defaults: UserDefaults = .standard
    var key = "preferences.v2"

    func load() -> Preferences? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(Preferences.self, from: data)
    }

    func save(_ preferences: Preferences) {
        guard let data = try? JSONEncoder().encode(preferences) else { return }
        defaults.set(data, forKey: key)
    }
}
