import CoreGraphics
import Foundation
import Testing
@testable import PeekGlassData

@Suite struct DemoScreenTests {
    @Test(arguments: DemoScene.allCases)
    func drawsEverySceneAtTheModelsResolution(scene: DemoScene) {
        let screen = DemoScreen(model: "iPhone 17 Pro", screenshot: nil, scene: scene)
        let size = (screen.image.width, screen.image.height)
        #expect(size == (scene.isLandscape ? (2622, 1206) : (1206, 2622)))
        #expect(screen.deviceName == "iPhone 17 Pro")
    }

    @Test func drawsOnATablet() {
        let screen = DemoScreen(model: "iPad Pro 13″ (M4, M5)", screenshot: nil, scene: .home)
        #expect(screen.image.height > screen.image.width)
    }

    @Test func readsTheSceneArgument() {
        #expect(DemoScene(argument: "Home") == .home)
        #expect(DemoScene(argument: nil) == .lock)
        #expect(DemoScene(argument: "unknown") == .lock)
    }
}
