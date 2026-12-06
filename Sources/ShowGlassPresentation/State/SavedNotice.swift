import Foundation
import ShowGlassDomain

/// A short confirmation shown in the window after something was saved.
struct SavedNotice: Equatable {
    let id = UUID()
    let text: String
    /// The saved file, if there is one to show in Finder.
    let url: URL?
}
