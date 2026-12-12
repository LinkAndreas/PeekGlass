import Foundation
import Observation
import PeekGlassDomain
import PeekGlassShared

/// Access to the Desktop as the user granted it, kept across launches as a security-scoped
/// bookmark in the user defaults, along with whether they were asked.
@MainActor @Observable
public final class BookmarkedDesktopAccess: DesktopAccess {
    public private(set) var grantedFolder: URL?
    public private(set) var wasAsked: Bool
    public let desktop: URL

    @ObservationIgnored private let defaults: UserDefaults
    private static let bookmarkKey = "desktop.bookmark"
    private static let askedKey = "desktop.asked"

    public init(defaults: UserDefaults = .standard, desktop: URL = HomeFolders.desktop) {
        self.defaults = defaults
        self.desktop = desktop
        wasAsked = defaults.bool(forKey: Self.askedKey)
        grantedFolder = SecurityScopedBookmarks.resolve(defaults.data(forKey: Self.bookmarkKey))
    }

    public func record(answer: URL?) {
        wasAsked = true
        defaults.set(true, forKey: Self.askedKey)
        guard let answer, Self.isSameFolder(answer, desktop),
              let bookmark = SecurityScopedBookmarks.data(for: answer) else { return }
        defaults.set(bookmark, forKey: Self.bookmarkKey)
        grantedFolder = SecurityScopedBookmarks.resolve(bookmark) ?? answer
    }

    static func isSameFolder(_ a: URL, _ b: URL) -> Bool {
        a.standardizedFileURL.resolvingSymlinksInPath().path == b.standardizedFileURL.resolvingSymlinksInPath().path
    }
}
