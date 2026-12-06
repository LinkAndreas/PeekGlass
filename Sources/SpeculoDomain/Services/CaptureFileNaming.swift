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
}
