import SwiftUI
import PeekGlassDomain

/// The focused mirror window's session and window, for the menu bar.
struct MirrorContext {
    let session: MirrorViewModel
    let window: WindowController
}

private struct MirrorContextKey: FocusedValueKey {
    typealias Value = MirrorContext
}

extension FocusedValues {
    var mirror: MirrorContext? {
        get { self[MirrorContextKey.self] }
        set { self[MirrorContextKey.self] = newValue }
    }
}
