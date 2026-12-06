import Foundation

/// Keeps access to folders and pictures the user chose, across launches. The App Sandbox
/// only grants a chosen file until the app quits; a security-scoped bookmark brings it back.
/// Access to a resolved bookmark is held for the rest of the run.
enum SecurityScopedBookmarks {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var accessed: Set<String> = []

    static func data(for url: URL?) -> Data? {
        try? url?.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
    }

    static func resolve(_ data: Data?) -> URL? {
        guard let data else { return nil }
        var isStale = false
        guard let url = try? URL(resolvingBookmarkData: data, options: .withSecurityScope,
                                 relativeTo: nil, bookmarkDataIsStale: &isStale) else { return nil }
        lock.withLock {
            if accessed.insert(url.path).inserted { _ = url.startAccessingSecurityScopedResource() }
        }
        return url
    }
}
