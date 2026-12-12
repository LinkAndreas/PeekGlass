import Foundation
import Testing
@testable import PeekGlassData

/// The Desktop is asked for once, and only the Desktop itself grants access.
@MainActor
struct DesktopAccessTests {
    private let desktop = FileManager.default.temporaryDirectory.appendingPathComponent("Desktop-\(UUID())", isDirectory: true)

    private func makeDefaults() -> UserDefaults {
        let name = "DesktopAccessTests-\(UUID())"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    @Test func startsUnasked() {
        let access = BookmarkedDesktopAccess(defaults: makeDefaults(), desktop: desktop)
        #expect(!access.wasAsked)
        #expect(access.grantedFolder == nil)
    }

    @Test func cancellingIsRememberedWithoutAccess() {
        let defaults = makeDefaults()
        BookmarkedDesktopAccess(defaults: defaults, desktop: desktop).record(answer: nil)
        let reopened = BookmarkedDesktopAccess(defaults: defaults, desktop: desktop)
        #expect(reopened.wasAsked)
        #expect(reopened.grantedFolder == nil)
    }

    @Test func anotherFolderGrantsNothing() {
        let access = BookmarkedDesktopAccess(defaults: makeDefaults(), desktop: desktop)
        access.record(answer: FileManager.default.temporaryDirectory)
        #expect(access.wasAsked)
        #expect(access.grantedFolder == nil)
    }

    @Test func comparesFoldersByPath() {
        #expect(BookmarkedDesktopAccess.isSameFolder(URL(fileURLWithPath: "/Users/a/Desktop/"),
                                                     URL(fileURLWithPath: "/Users/a/Desktop")))
        #expect(!BookmarkedDesktopAccess.isSameFolder(URL(fileURLWithPath: "/Users/a/Desktop/Shots"),
                                                      URL(fileURLWithPath: "/Users/a/Desktop")))
    }
}
