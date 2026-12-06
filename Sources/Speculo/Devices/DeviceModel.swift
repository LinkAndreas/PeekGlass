import CoreGraphics

enum DeviceKind: Sendable {
    case phone, tablet

    /// Before the first picture arrives, the device's name is the only hint.
    init(guessingFrom name: String) {
        self = name.localizedCaseInsensitiveContains("iPad") ? .tablet : .phone
    }

    var symbol: String {
        switch self {
        case .phone: "iphone"
        case .tablet: "ipad"
        }
    }
}

/// One display of a device: its resolution and how it sits in the device.
struct DeviceDisplay: Sendable, Equatable {
    let pixels: PixelSize
    let frame: DeviceFrame
}

/// A device in the catalog. Most have one display; a foldable like iPhone Duo has two, and the
/// mirror window keeps the device's real-world scale when it switches between them.
struct DeviceModel: Sendable, Equatable {
    let name: String
    let kind: DeviceKind
    let displays: [DeviceDisplay]

    static func iPhone(_ name: String, _ width: Int, _ height: Int, _ frame: DeviceFrame) -> DeviceModel {
        DeviceModel(name: name, kind: .phone, displays: [DeviceDisplay(pixels: PixelSize(width, height), frame: frame)])
    }

    static func iPad(_ name: String, _ width: Int, _ height: Int, _ frame: DeviceFrame = .tablet()) -> DeviceModel {
        DeviceModel(name: name, kind: .tablet, displays: [DeviceDisplay(pixels: PixelSize(width, height), frame: frame)])
    }
}

/// The device and display behind a video size, or a best guess for a device not in the catalog.
struct ResolvedDisplay: Sendable, Equatable {
    /// Nil for a device the catalog doesn't know yet.
    let model: DeviceModel?
    let frame: DeviceFrame
    let kind: DeviceKind

    /// True if both are displays of the same device, e.g. an iPhone Duo folded and unfolded.
    func isSameDevice(as other: ResolvedDisplay) -> Bool {
        if let model, let otherModel = other.model { return model.name == otherModel.name }
        return self == other
    }
}
