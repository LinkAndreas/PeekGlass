import CoreGraphics
import Testing
@testable import ShowGlassDomain

/// Guards the catalog as devices are added.
struct DeviceCatalogTests {
    @Test func devicesSharingAResolutionShareAFrame() {
        var frames: [PixelSize: (String, DeviceFrame)] = [:]
        for model in DeviceCatalog.models {
            for display in model.displays {
                if let (other, frame) = frames[display.pixels] {
                    #expect(frame == display.frame, "\(model.name) and \(other) share \(display.pixels) but not a frame")
                } else {
                    frames[display.pixels] = (model.name, display.frame)
                }
            }
        }
    }

    @Test func namesAreUnique() {
        let names = DeviceCatalog.models.map(\.name)
        #expect(Set(names).count == names.count)
    }

    @Test(arguments: DeviceCatalog.models)
    func framesArePlausible(_ model: DeviceModel) {
        for display in model.displays {
            let frame = display.frame
            #expect((100...600).contains(frame.ppi), "\(model.name): ppi")
            #expect(frame.screenRadius >= 0 && frame.screenRadius < 0.5, "\(model.name): screen radius")
            #expect(frame.outerRadius >= frame.screenRadius, "\(model.name): outer radius inside screen radius")
            for bezel in [frame.side, frame.top, frame.bottom] {
                #expect(bezel >= 0 && bezel < 0.5, "\(model.name): bezel")
            }
            // Within a few inches of any real iPhone or iPad.
            let size = DeviceLayout(screenPixels: CGSize(width: display.pixels.short, height: display.pixels.long), flip: false)
                .physicalSize(bezel: true)
            #expect((2...13).contains(max(size.width, size.height)), "\(model.name): \(size) inches")
        }
    }

    @Test func iPhoneDuoMatchesBothDisplaysAtItsRealSize() {
        let closed = DeviceLayout(screenPixels: CGSize(width: 1398, height: 2034), flip: false)
        let open = DeviceLayout(screenPixels: CGSize(width: 2670, height: 1878), flip: false)
        #expect(closed.device.model?.name == "iPhone Duo")
        #expect(closed.device.isSameDevice(as: open.device))
        #expect(closed.device.frame.cutout == .island)
        #expect(open.device.frame.cutout == .none)
        // Apple: closed 84.1 × 117.8 mm, open 164.6 × 117.8 mm.
        let mm = { (inches: CGFloat) in inches * 25.4 }
        #expect(abs(mm(closed.physicalSize(bezel: true).width) - 84.1) < 2)
        #expect(abs(mm(open.physicalSize(bezel: true).width) - 164.6) < 2)
        #expect(abs(mm(open.physicalSize(bezel: true).height) - 117.8) < 2)
    }

    /// The newest devices, with the screen diagonal Apple measures as a plain rectangle.
    @Test(arguments: [
        ("iPhone 18 Pro", 1206, 2622, 6.27, DeviceKind.phone),
        ("iPhone 18 Pro Max", 1320, 2868, 6.86, .phone),
        ("iPhone 17e", 1170, 2532, 6.06, .phone),
        ("iPad mini (A20 Pro)", 1512, 2316, 8.48, .tablet)
    ])
    func recentDevicesAreKnownAtTheirRealSize(_ name: String, _ width: Int, _ height: Int,
                                              _ diagonal: Double, _ kind: DeviceKind) throws {
        let model = try #require(DeviceCatalog.models.first { $0.name == name })
        let display = try #require(model.displays.first)
        #expect(display.pixels == PixelSize(width, height))
        #expect(model.kind == kind)
        let pixels = Double(width * width + height * height).squareRoot()
        #expect(abs(pixels / display.frame.ppi - diagonal) < 0.05)
        #expect(DeviceCatalog.resolve(CGSize(width: width, height: height)).model != nil)
    }

    @Test func differentDevicesAreNotTheSame() {
        let phone = DeviceCatalog.resolve(CGSize(width: 1206, height: 2622))
        let pad = DeviceCatalog.resolve(CGSize(width: 2064, height: 2752))
        #expect(!phone.isSameDevice(as: pad))
        #expect(pad.kind == .tablet)
    }

    @Test func unknownSizesGetAGuessedFrame() {
        #expect(DeviceCatalog.resolve(CGSize(width: 1500, height: 2000)).kind == .tablet)
        #expect(DeviceCatalog.resolve(CGSize(width: 1100, height: 2500)).kind == .phone)
        #expect(DeviceCatalog.resolve(CGSize(width: 1100, height: 2500)).model == nil)
    }
}
