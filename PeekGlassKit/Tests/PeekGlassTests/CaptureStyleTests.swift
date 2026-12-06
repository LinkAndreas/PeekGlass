import CoreGraphics
import Foundation
import Testing
import PeekGlassDomain
@testable import PeekGlassData

struct CaptureStyleTests {
    private let phone = CGSize(width: 1000, height: 2000)

    @Test func plainStyleIsTheContentItself() {
        let composition = CaptureStyle().compose(content: phone)
        #expect(composition.canvas == phone)
        #expect(composition.device == CGRect(origin: .zero, size: phone))
    }

    @Test func paddingSurroundsTheDeviceEvenly() {
        let style = CaptureStyle(background: .gradient(.ocean), padding: 0.1)
        let composition = style.compose(content: phone)
        #expect(composition.canvas == CGSize(width: 1400, height: 2400))
        #expect(composition.device.origin == CGPoint(x: 200, y: 200))
    }

    @Test(arguments: CaptureAspect.allCases.filter { $0 != .auto })
    func aspectShapesTheCanvasAndCentresTheDevice(_ aspect: CaptureAspect) throws {
        let style = CaptureStyle(background: .color(.white), padding: 0.05, aspect: aspect)
        let composition = style.compose(content: phone)
        let ratio = try #require(aspect.ratio)
        #expect(abs(composition.canvas.width / composition.canvas.height - ratio) < 0.0001)
        #expect(composition.canvas.width >= phone.width + 200 - 0.001)
        #expect(composition.canvas.height >= phone.height + 200 - 0.001)
        #expect(abs(composition.device.midX - composition.canvas.width / 2) < 0.0001)
        #expect(abs(composition.device.midY - composition.canvas.height / 2) < 0.0001)
    }

    @Test(arguments: [
        CaptureStyle(),
        CaptureStyle(background: .gradient(.sunset), padding: 0.2, shadow: false, aspect: .story),
        CaptureStyle(background: .color(RGBA(red: 0.25, green: 0.5, blue: 1)), padding: 0, aspect: .square),
        CaptureStyle(background: .image(URL(fileURLWithPath: "/tmp/wall.heic")), padding: 0.3, aspect: .landscape),
    ])
    func roundTrips(_ style: CaptureStyle) throws {
        let data = try JSONEncoder().encode(CaptureStyleRecord(style))
        #expect(try JSONDecoder().decode(CaptureStyleRecord.self, from: data).style == style)
    }

    @Test func transparencyOnlyWithoutBackground() {
        #expect(Preferences(frame: .dark).capturesHaveTransparency)
        #expect(!Preferences(frame: .none).capturesHaveTransparency)
        #expect(!Preferences(frame: .dark, captureStyle: CaptureStyle(background: .gradient(.mint))).capturesHaveTransparency)
    }
}

@Suite struct BackgroundPresetTests {
    @Test func solidsAreDistinctAndFoundByColor() {
        let colors = SolidPreset.allCases.map(\.color)
        #expect(Set(colors).count == colors.count)
        for solid in SolidPreset.allCases {
            #expect(SolidPreset(solid.color) == solid)
        }
        #expect(SolidPreset(RGBA(hex: 0x123456)) == nil)
    }

    @Test func gradientsHaveAtLeastTwoStops() {
        #expect(BackgroundPreset.allCases.allSatisfy { $0.colors.count >= 2 })
    }
}
