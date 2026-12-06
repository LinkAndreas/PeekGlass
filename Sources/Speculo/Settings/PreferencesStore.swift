/// Where preferences are kept between launches.
protocol PreferencesStore {
    func load() -> Preferences?
    func save(_ preferences: Preferences)
}
