import Observation
import ShowGlassDomain

/// The user's preferences, observable by the UI and saved on every change.
@MainActor @Observable
public final class AppSettings {
    public var prefs: Preferences {
        didSet {
            guard prefs != oldValue else { return }
            store.save(prefs)
        }
    }

    @ObservationIgnored private let store: PreferencesStore

    public init(store: PreferencesStore) {
        self.store = store
        prefs = store.load() ?? Preferences()
    }
}
