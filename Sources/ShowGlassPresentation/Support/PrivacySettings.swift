import Foundation

/// The panes of System Settings › Privacy & Security that control ShowGlass's access.
enum PrivacySettings {
    static let camera = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera")!
    static let microphone = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!
}
