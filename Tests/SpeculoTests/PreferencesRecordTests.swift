import Foundation
import Testing
import SpeculoDomain
@testable import SpeculoData

/// The stored format must keep loading what earlier versions saved.
struct PreferencesRecordTests {
    @Test(arguments: [FrameStyle.dark, .light, .none])
    func roundTrips(_ frame: FrameStyle) throws {
        let preferences = Preferences(frame: frame, flipLandscape: true, playAudio: false,
                                      openWindowsAutomatically: false, bringToFrontOnConnect: false,
                                      keepNewWindowsOnTop: true, quitWhenLastWindowCloses: false,
                                      includeFrameInCaptures: false,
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
        let json = Data(#"{"frame":"titanium"}"#.utf8)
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
}
