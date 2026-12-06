import Foundation
import Testing
import PeekGlassDomain

/// Captures taken within the same second must not replace each other.
struct CaptureFileNamingTests {
    private let folder = URL(fileURLWithPath: "/tmp/Captures", isDirectory: true)
    private let date = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func freeNameIsUsedAsIs() {
        let url = CaptureFileNaming().url(in: folder, deviceName: "iPhone", fileExtension: "png", date: date) { _ in false }
        #expect(url.lastPathComponent.hasPrefix("iPhone "))
        #expect(url.pathExtension == "png")
        #expect(!url.deletingPathExtension().lastPathComponent.hasSuffix(" 2"))
    }

    @Test func takenNamesGetANumber() {
        let naming = CaptureFileNaming()
        let first = naming.url(in: folder, deviceName: "iPhone", fileExtension: "mov", date: date) { _ in false }
        var taken: Set<URL> = [first]
        let second = naming.url(in: folder, deviceName: "iPhone", fileExtension: "mov", date: date) { taken.contains($0) }
        taken.insert(second)
        let third = naming.url(in: folder, deviceName: "iPhone", fileExtension: "mov", date: date) { taken.contains($0) }
        #expect(second.deletingPathExtension().lastPathComponent == first.deletingPathExtension().lastPathComponent + " 2")
        #expect(third.deletingPathExtension().lastPathComponent == first.deletingPathExtension().lastPathComponent + " 3")
        #expect(Set([first, second, third]).count == 3)
    }
}
