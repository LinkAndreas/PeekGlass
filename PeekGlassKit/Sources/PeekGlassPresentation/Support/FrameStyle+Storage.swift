import PeekGlassDomain

extension FrameStyle {
    /// The case's name, for remembering a finish in the user defaults.
    var storageKey: String { String(describing: self) }

    /// The finish stored under `storageKey`; black for anything unknown.
    init(storageKey: String) {
        self = Self.allCases.first { $0.storageKey == storageKey && $0 != .none } ?? .dark
    }
}
