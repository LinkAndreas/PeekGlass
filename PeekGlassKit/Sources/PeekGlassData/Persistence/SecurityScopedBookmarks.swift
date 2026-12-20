import Foundation

/// Keeps access to folders and pictures the user chose, across launches. The App Sandbox
/// only grants a chosen file until the app quits; a security-scoped bookmark brings it back.
/// Access to a resolved bookmark is held for the rest of the run.
enum SecurityScopedBookmarks {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var accessed: Set<String> = []
    /// Bookmarks already made or read, by path. Preferences are saved on every change (each step
    /// of a slider), and making a bookmark asks the sandbox each time; a folder's doesn't change.
    nonisolated(unsafe) private static var cache: [String: Data] = [:]

    static func data(for url: URL?) -> Data? {
        guard let url else { return nil }
        let key = url.standardizedFileURL.path
        if let cached = lock.withLock({ cache[key] }) { return cached }
        guard let data = try? url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil,
                                               relativeTo: nil) else { return nil }
        lock.withLock { cache[key] = data }
        return data
    }

    static func resolve(_ data: Data?) -> URL? {
        guard let data else { return nil }
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope,
                                 relativeTo: nil, bookmarkDataIsStale: &isStale) else { return nil }
        lock.withLock {
            if accessed.insert(url.path).inserted { _ = url.startAccessingSecurityScopedResource() }
            // A stale bookmark is left out, so the next save makes a fresh one.
            if !isStale { cache[url.standardizedFileURL.path] = data }
        }
        return url
    }
}
