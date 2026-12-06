import Foundation

/// Captures the current picture exactly as the window shows it and puts it on the clipboard.
@MainActor
public protocol Screenshotting {
    /// Also saves it to `url` if one is given. Returns false if there's no picture yet.
    func capture(preferences: Preferences, saveTo url: URL?,
                 completion: @escaping @MainActor (Result<Void, Error>) -> Void) -> Bool
}
