import Foundation
import Testing
import SpeculoDomain
@testable import SpeculoData

/// The stored format must keep loading what earlier versions saved.
struct PreferencesRecordTests {
    @Test(arguments: FrameStyle.allCases)
    func roundTrips(_ frame: FrameStyle) throws {
        let preferences = Preferences(frame: frame, customFrameColor: RGBA(red: 0.5, green: 0.25, blue: 0.75),
                                      flipLandscape: true, playAudio: false, fullScreenBackground: .gradient(.ocean),
                                      openWindowsAutomatically: false, bringToFrontOnConnect: false,
                                      keepNewWindowsOnTop: true, quitWhenLastWindowCloses: false,
                                      includeFrameInCaptures: false, captureStyle: CaptureStyle(background: .gradient(.mint)),
                                      overridesStatusBar: true,
                                      statusBar: StatusBarOverride(time: "10:09", airplaneMode: true, cellularBars: 2,
                                                                   network: .lte, wifiBars: 1, batteryLevel: 37,
                                                                   charging: true, showsBatteryPercentage: true),
                                      screenshotFolder: URL(fileURLWithPath: "/tmp/Shots", isDirectory: true),
                                      recordingFolder: URL(fileURLWithPath: "/tmp/Movies", isDirectory: true),
                                      copyScreenshotWhenSaving: false, playScreenshotSound: false)
        let data = try JSONEncoder().encode(PreferencesRecord(preferences))
        #expect(try JSONDecoder().decode(PreferencesRecord.self, from: data).preferences == preferences)
    }

    @Test func storesStableNames() throws {
        let data = try JSONEncoder().encode(PreferencesRecord(Preferences(frame: .light)))
        let json = try #require(String(data: data, encoding: .utf8))
        #expect(json.contains(#""frame":"light""#))
    }

    @Test func missingAndUnknownValuesFallBackToDefaults() throws {
        let json = Data(#"{"frame":"chrome"}"#.utf8)
        #expect(try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences == Preferences())
    }

    /// Preferences saved before the Settings window existed keep their values and get the new defaults.
    @Test func earlierFormatLoadsWithNewDefaults() throws {
        let json = Data(#"{"frame":"none","flipLandscape":true,"playAudio":false}"#.utf8)
        let loaded = try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences
        #expect(loaded == Preferences(frame: .none, flipLandscape: true, playAudio: false))
    }

    @Test func capturesCanLeaveTheFrameOut() {
        #expect(Preferences(frame: .light, includeFrameInCaptures: false).forCapture.frame == .none)
        #expect(Preferences(frame: .light).forCapture.frame == .light)
    }

    @Test func customFrameUsesItsColor() {
        let color = RGBA(red: 0.1, green: 0.2, blue: 0.3)
        #expect(Preferences(frame: .custom, customFrameColor: color).bezelColor == color)
        #expect(Preferences(frame: .none).frameColor == nil)
        #expect(FrameStyle.allCases.filter { $0 != .custom && $0 != .none }.allSatisfy { $0.color != nil })
    }

    /// A value in an unexpected shape loses only itself, not the other preferences.
    @Test func unreadableValueKeepsTheOthers() throws {
        let json = Data(#"{"frame":"light","playAudio":false,"captureStyle":{"background":"gradient"},"keepNewWindowsOnTop":"yes"}"#.utf8)
        let loaded = try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences
        #expect(loaded.frame == .light)
        #expect(loaded.playAudio == false)
        #expect(loaded.keepNewWindowsOnTop == false)
    }

    /// A clean status bar saved before the custom one keeps its time.
    @Test func earlierStatusBarTimeLoads() throws {
        let json = Data(#"{"cleanStatusBar":true,"statusBarTime":"12:00"}"#.utf8)
        let loaded = try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences
        #expect(loaded.overridesStatusBar)
        #expect(loaded.statusBar == StatusBarOverride(time: "12:00"))
    }

    @Test func outOfRangeStatusBarValuesAreClamped() throws {
        let json = Data(#"{"statusBar":{"batteryLevel":140,"cellularBars":-1,"network":"6G"}}"#.utf8)
        let bar = try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences.statusBar
        #expect(bar.batteryLevel == 100)
        #expect(bar.cellularBars == 0)
        #expect(bar.network == .wifi)
    }
}
