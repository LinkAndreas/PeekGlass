import Foundation
import Testing
import PeekGlassDomain
@testable import PeekGlassData

/// The stored format must keep loading what earlier versions saved.
struct PreferencesRecordTests {
    @Test(arguments: FrameStyle.allCases)
    func roundTrips(_ frame: FrameStyle) throws {
        let preferences = Preferences(frame: frame, customFrameColor: RGBA(red: 0.5, green: 0.25, blue: 0.75),
                                      flipLandscape: true, playAudio: false, fullScreenBackground: .gradient(.ocean),
                                      fullScreenBackgroundColor: RGBA(red: 1, green: 0, blue: 0),
                                      openWindowsAutomatically: false, bringToFrontOnConnect: false,
                                      keepNewWindowsOnTop: true, quitWhenLastWindowCloses: false,
                                      includeFrameInCaptures: false, captureStyle: CaptureStyle(background: .gradient(.mint)),
                                      captureBackgroundColor: RGBA(red: 0, green: 0.5, blue: 1),
                                      screenshotFolder: URL(fileURLWithPath: "/tmp/Shots", isDirectory: true),
                                      recordingFolder: URL(fileURLWithPath: "/tmp/Movies", isDirectory: true),
                                      recordingFormat: .mov,
                                      copyScreenshotWhenSaving: false, playScreenshotSound: false)
        let data = try JSONEncoder().encode(PreferencesRecord(preferences))
        #expect(try JSONDecoder().decode(PreferencesRecord.self, from: data).preferences == preferences)
    }

    @Test func storesStableNames() throws {
        let data = try JSONEncoder().encode(PreferencesRecord(Preferences(frame: .light)))
        let json = try #require(String(data: data, encoding: .utf8))
        #expect(json.contains(#""frame":"light""#))
    }

    @Test(arguments: RecordingFormat.allCases)
    func recordingFormatRoundTrips(_ format: RecordingFormat) throws {
        let data = try JSONEncoder().encode(PreferencesRecord(Preferences(recordingFormat: format)))
        #expect(try JSONDecoder().decode(PreferencesRecord.self, from: data).preferences.recordingFormat == format)
    }

    @Test func recordingsAreMP4UnlessChosenOtherwise() throws {
        #expect(Preferences().recordingFormat == .mp4)
        let json = Data(#"{"recordingFormat":"avi"}"#.utf8)
        #expect(try JSONDecoder().decode(PreferencesRecord.self, from: json).preferences.recordingFormat == .mp4)
    }

    /// Transparent corners survive only in a format that can hold them.
    @Test func onlyMOVRecordingsKeepTransparency() {
        let transparent = Preferences(frame: .dark)
        #expect(transparent.capturesHaveTransparency)
        #expect(!transparent.recordingsHaveTransparency)
        #expect(Preferences(frame: .dark, recordingFormat: .mov).recordingsHaveTransparency)
        #expect(!Preferences(frame: .dark, recordingFormat: .mp4H264).recordingsHaveTransparency)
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
}
