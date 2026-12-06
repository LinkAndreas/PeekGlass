import Foundation

/// File names for captures: "Andreas’s iPhone 2026-12-06 at 11.22.03".
public struct CaptureFileNaming: Sendable {
    public init() {}

    public func stem(deviceName: String?, date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd 'at' HH.mm.ss"
        let name = (deviceName ?? "Device").replacingOccurrences(of: "/", with: "-")
        return "\(name) \(formatter.string(from: date))"
    }

    /// A file in `folder` that isn't taken yet: captures in the same second get " 2", " 3", …,
    /// like the system's own screenshots, instead of replacing each other.
    public func url(in folder: URL, deviceName: String?, fileExtension: String, date: Date = Date(),
                    isTaken: (URL) -> Bool) -> URL {
        let stem = stem(deviceName: deviceName, date: date)
        var url = folder.appendingPathComponent(stem).appendingPathExtension(fileExtension)
        var number = 2
        while isTaken(url) {
            url = folder.appendingPathComponent("\(stem) \(number)").appendingPathExtension(fileExtension)
            number += 1
        }
        return url
    }
}
