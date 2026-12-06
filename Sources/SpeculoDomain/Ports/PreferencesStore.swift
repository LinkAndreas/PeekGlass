/// Where preferences are kept between launches.
public protocol PreferencesStore {
    func load() -> Preferences?
    func save(_ preferences: Preferences)
}
