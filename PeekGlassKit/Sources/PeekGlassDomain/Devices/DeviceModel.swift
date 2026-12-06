import Foundation

public enum DeviceKind: Sendable {
    case phone, tablet

    /// Before the first picture arrives, the device's name is the only hint.
    public init(guessingFrom name: String) {
        self = name.localizedCaseInsensitiveContains("iPad") ? .tablet : .phone
    }

    /// The picture size assumed until the first frame arrives, so an iPad waiting to be
    /// unlocked already shows an iPad.
    public var placeholderPixels: CGSize {
        switch self {
        case .phone: CGSize(width: 1179, height: 2556)
        case .tablet: CGSize(width: 1640, height: 2360)
        }
    }

    public var symbol: String {
        switch self {
        case .phone: "iphone"
        case .tablet: "ipad"
        }
    }
}

/// One display of a device: its resolution and how it sits in the device.
public struct DeviceDisplay: Sendable, Equatable {
    public let pixels: PixelSize
    public let frame: DeviceFrame
}

/// A device in the catalog. Most have one display; a foldable like iPhone Duo has two, and the
/// mirror window keeps the device's real-world scale when it switches between them.
public struct DeviceModel: Sendable, Equatable {
    public let name: String
    public let kind: DeviceKind
    public let displays: [DeviceDisplay]

    public static func iPhone(_ name: String, _ width: Int, _ height: Int, _ frame: DeviceFrame) -> DeviceModel {
        DeviceModel(name: name, kind: .phone, displays: [DeviceDisplay(pixels: PixelSize(width, height), frame: frame)])
    }

    public static func iPad(_ name: String, _ width: Int, _ height: Int, _ frame: DeviceFrame = .tablet()) -> DeviceModel {
        DeviceModel(name: name, kind: .tablet, displays: [DeviceDisplay(pixels: PixelSize(width, height), frame: frame)])
    }
}

/// The device and display behind a video size, or a best guess for a device not in the catalog.
public struct ResolvedDisplay: Sendable, Equatable {
    /// Nil for a device the catalog doesn't know yet.
    public let model: DeviceModel?
    public let frame: DeviceFrame
    public let kind: DeviceKind

    /// True if both are displays of the same device, e.g. an iPhone Duo folded and unfolded.
    public func isSameDevice(as other: ResolvedDisplay) -> Bool {
        if let model, let otherModel = other.model { return model.name == otherModel.name }
        return self == other
    }
}
