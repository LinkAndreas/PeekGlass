import CoreGraphics
import Testing
import SpeculoDomain

struct StatusBarLayoutTests {
    @Test func islandPhoneKeepsTheIslandClear() throws {
        let layout = DeviceLayout(screenPixels: CGSize(width: 1179, height: 2556), flip: false)
        let bar = try #require(StatusBarLayout(layout: layout))
        let island = try #require(layout.geometry(in: CGRect(origin: .zero, size: layout.screenPixels), bezel: false).cutout?.rect)
        #expect(bar.patches.count == 2)
        #expect(bar.patches.allSatisfy { !$0.intersects(island) })
        #expect(bar.time.x < island.minX && bar.iconsTrailing.x > island.maxX)
        #expect(abs(bar.band.height - 54 * 3) < 10)
    }

    @Test func phonesHaveNoStatusBarInLandscape() {
        #expect(StatusBarLayout(layout: DeviceLayout(screenPixels: CGSize(width: 2556, height: 1179), flip: false)) == nil)
    }

    @Test func iPadTimeIsLeading() throws {
        let bar = try #require(StatusBarLayout(layout: DeviceLayout(screenPixels: CGSize(width: 1640, height: 2360), flip: false)))
        #expect(bar.timeLeading)
        #expect(bar.patches == [bar.band])
    }
}
