import Foundation

/// Every device ShowGlass knows. To support a new device, add one line here (or reuse one by adding
/// its name). Devices that share a resolution share a frame; `DeviceCatalogTests` checks that.
public enum DeviceCatalog {
    public static let models: [DeviceModel] = phones + foldables + tablets

    public static let phones: [DeviceModel] = [
        // iPhone 18 Pro's Dynamic Island is narrower, but it outputs the same picture size as the
        // 17 Pro, so the two can't be told apart and share a frame.
        .iPhone("iPhone 18 Pro", 1206, 2622, .island(radius: 0.154, side: 0.036)),
        .iPhone("iPhone 17 Pro", 1206, 2622, .island(radius: 0.154, side: 0.036)),
        .iPhone("iPhone 17", 1206, 2622, .island(radius: 0.154, side: 0.036)),
        .iPhone("iPhone 16 Pro", 1206, 2622, .island(radius: 0.154, side: 0.036)),
        .iPhone("iPhone 18 Pro Max", 1320, 2868, .island(radius: 0.141, side: 0.036)),
        .iPhone("iPhone 17 Pro Max", 1320, 2868, .island(radius: 0.141, side: 0.036)),
        .iPhone("iPhone 16 Pro Max", 1320, 2868, .island(radius: 0.141, side: 0.036)),
        .iPhone("iPhone Air", 1260, 2736, .island(radius: 0.148, side: 0.036)),
        .iPhone("iPhone 16", 1179, 2556, .island(radius: 0.140)),
        .iPhone("iPhone 15 Pro", 1179, 2556, .island(radius: 0.140)),
        .iPhone("iPhone 15", 1179, 2556, .island(radius: 0.140)),
        .iPhone("iPhone 14 Pro", 1179, 2556, .island(radius: 0.140)),
        .iPhone("iPhone 16 Plus", 1290, 2796, .island(radius: 0.128)),
        .iPhone("iPhone 15 Pro Max", 1290, 2796, .island(radius: 0.128)),
        .iPhone("iPhone 15 Plus", 1290, 2796, .island(radius: 0.128)),
        .iPhone("iPhone 14 Pro Max", 1290, 2796, .island(radius: 0.128)),
        .iPhone("iPhone 17e", 1170, 2532, .notch(radius: 0.121)),
        .iPhone("iPhone 16e", 1170, 2532, .notch(radius: 0.121)),
        .iPhone("iPhone 14", 1170, 2532, .notch(radius: 0.121)),
        .iPhone("iPhone 13 / 13 Pro", 1170, 2532, .notch(radius: 0.121)),
        .iPhone("iPhone 12 / 12 Pro", 1170, 2532, .notch(radius: 0.121)),
        .iPhone("iPhone 14 Plus", 1284, 2778, .notch(radius: 0.125, ppi: 458)),
        .iPhone("iPhone 13 Pro Max", 1284, 2778, .notch(radius: 0.125, ppi: 458)),
        .iPhone("iPhone 12 Pro Max", 1284, 2778, .notch(radius: 0.125, ppi: 458)),
        .iPhone("iPhone 13 mini / 12 mini", 1080, 2340, .notch(radius: 0.117, ppi: 476)),
        .iPhone("iPhone X / XS / 11 Pro", 1125, 2436, .notch(radius: 0.104, side: 0.055, ppi: 458)),
        .iPhone("iPhone XS Max / 11 Pro Max", 1242, 2688, .notch(radius: 0.094, side: 0.055, ppi: 458)),
        .iPhone("iPhone XR / 11", 828, 1792, .notch(radius: 0.100, side: 0.065, ppi: 326)),
        .iPhone("iPhone SE / 8", 750, 1334, .homeButtonPhone(ppi: 326)),
        .iPhone("iPhone SE (1st generation)", 640, 1136, .homeButtonPhone(ppi: 326)),
        // Two outputs: standard and Display Zoom. Same glass, so the same real-world size.
        DeviceModel(name: "iPhone 8 Plus", kind: .phone, displays: [
            DeviceDisplay(pixels: PixelSize(1242, 2208), frame: .homeButtonPhone(ppi: 401)),
            DeviceDisplay(pixels: PixelSize(1080, 1920), frame: .homeButtonPhone(ppi: 349))
        ])
    ]

    /// From Apple's specs: closed 84.1 × 117.8 mm with a 5.4″ outer display and its Dynamic Island;
    /// open 164.6 × 117.8 mm with a 7.6″ inner display whose camera sits under the screen.
    public static let foldables: [DeviceModel] = [
        DeviceModel(name: "iPhone Duo", kind: .phone, displays: [
            DeviceDisplay(pixels: PixelSize(1398, 2034),
                          frame: DeviceFrame(ppi: 460, screenRadius: 0.13, side: 0.041, top: 0.031, bottom: 0.031,
                                             outerRadius: 0.175, cutout: .island)),
            DeviceDisplay(pixels: PixelSize(1878, 2670),
                          frame: DeviceFrame(ppi: 430, screenRadius: 0.09, side: 0.030, top: 0.030, bottom: 0.030,
                                             outerRadius: 0.123))
        ])
    ]

    public static let tablets: [DeviceModel] = [
        .iPad("iPad Pro 13″ (M4, M5)", 2064, 2752),
        .iPad("iPad Pro 12.9″", 2048, 2732),
        .iPad("iPad Air 13″ (M2–M4)", 2048, 2732),
        .iPad("iPad Pro 11″ (M4, M5)", 1668, 2420),
        .iPad("iPad Pro 11″", 1668, 2388),
        .iPad("iPad Air 11″ (4th generation to M4)", 1640, 2360),
        .iPad("iPad (10th generation, A16)", 1640, 2360),
        .iPad("iPad mini (A20 Pro)", 1512, 2316, .tablet(ppi: 326)),
        .iPad("iPad mini (6th generation, A17 Pro)", 1488, 2266, .tablet(ppi: 326)),
        .iPad("iPad (7th–9th generation)", 1620, 2160, .homeButtonTablet()),
        .iPad("iPad Pro 10.5″ / iPad Air (3rd generation)", 1668, 2224, .homeButtonTablet()),
        .iPad("iPad (5th–6th generation)", 1536, 2048, .homeButtonTablet())
    ]

    /// The device behind a video size. Unknown sizes get a frame guessed from their shape.
    public static func resolve(_ size: CGSize) -> ResolvedDisplay {
        let pixels = PixelSize(size)
        if let (model, display) = index[pixels] {
            return ResolvedDisplay(model: model, frame: display.frame, kind: model.kind)
        }
        if pixels.aspect < 1.6 {
            return ResolvedDisplay(model: nil, frame: .tablet(), kind: .tablet)
        }
        let phone = DeviceFrame(ppi: pixels.short > 1000 ? 460 : 326, screenRadius: 0.12,
                                side: 0.045, top: 0.045, bottom: 0.045, outerRadius: 0.17)
        return ResolvedDisplay(model: nil, frame: phone, kind: .phone)
    }

    /// First device listed for each resolution.
    private static let index: [PixelSize: (DeviceModel, DeviceDisplay)] = {
        var index: [PixelSize: (DeviceModel, DeviceDisplay)] = [:]
        for model in models {
            for display in model.displays where index[display.pixels] == nil {
                index[display.pixels] = (model, display)
            }
        }
        return index
    }()
}
