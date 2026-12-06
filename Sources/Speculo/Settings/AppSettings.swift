import Observation

/// The user's preferences, observable by the UI and saved on every change.
@MainActor @Observable
final class AppSettings {
    var prefs: Preferences {
        didSet {
            guard prefs != oldValue else { return }
            store.save(prefs)
        }
    }

    @ObservationIgnored private let store: PreferencesStore

    init(store: PreferencesStore) {
        self.store = store
        prefs = store.load() ?? Preferences()
    }
}
