import CoreGraphics
import Foundation

/// How screenshots and recordings are presented: the device on a background, with breathing
/// room, a shadow and a canvas shape. The default is the plain capture.
public struct CaptureStyle: Equatable, Sendable {
    public var background: CaptureBackground
    /// Space around the device, as a fraction of its long side.
    public var padding: Double
    public var shadow: Bool
    public var aspect: CaptureAspect

    public init(background: CaptureBackground = .none, padding: Double = 0.12,
                shadow: Bool = true, aspect: CaptureAspect = .auto) {
        self.background = background
        self.padding = padding
        self.shadow = shadow
        self.aspect = aspect
    }

    /// No background: padding and shadow only apply on a background.
    public var isPlain: Bool { background == .none }

    public static let paddingRange: ClosedRange<Double> = 0...0.35

    /// Where the device sits for content of `content` size: the canvas and the device's rect
    /// in it (top-left origin), at the content's own scale.
    public func compose(content: CGSize) -> CaptureComposition {
        guard !isPlain, content.width > 0, content.height > 0 else {
            return CaptureComposition(canvas: content, device: CGRect(origin: .zero, size: content))
        }
        let margin = max(content.width, content.height) * min(max(padding, Self.paddingRange.lowerBound),
                                                              Self.paddingRange.upperBound)
        var canvas = CGSize(width: content.width + 2 * margin, height: content.height + 2 * margin)
        if let ratio = aspect.ratio {
            if canvas.width / canvas.height < ratio {
                canvas.width = canvas.height * ratio
            } else {
                canvas.height = canvas.width / ratio
            }
        }
        let device = CGRect(x: (canvas.width - content.width) / 2, y: (canvas.height - content.height) / 2,
                            width: content.width, height: content.height)
        return CaptureComposition(canvas: canvas, device: device)
    }
}

/// A canvas and where the device goes on it.
public struct CaptureComposition: Equatable, Sendable {
    public let canvas: CGSize
    public let device: CGRect
}

/// What is behind the device.
public enum CaptureBackground: Equatable, Sendable {
    /// Transparent, exactly what the window shows.
    case none
    case gradient(BackgroundPreset)
    case color(RGBA)
    /// A picture, filling the canvas.
    case image(URL)
}

/// Curated gradients, top-left to bottom-right.
public enum BackgroundPreset: String, CaseIterable, Identifiable, Sendable {
    case berry, sunset, peach, ocean, mint, lavender, graphite, snow
    public var id: Self { self }

    public var colors: [RGBA] {
        switch self {
        case .berry: [RGBA(hex: 0xF0607F), RGBA(hex: 0x8E1F43)]
        case .sunset: [RGBA(hex: 0xFFC870), RGBA(hex: 0xF2762C), RGBA(hex: 0xE5506F)]
        case .peach: [RGBA(hex: 0xFFE3D3), RGBA(hex: 0xF7B4A7)]
        case .ocean: [RGBA(hex: 0x5FB8FF), RGBA(hex: 0x1F4FC9)]
        case .mint: [RGBA(hex: 0xA6EBCB), RGBA(hex: 0x2E9E8F)]
        case .lavender: [RGBA(hex: 0xD3C4FA), RGBA(hex: 0x6E5BD8)]
        case .graphite: [RGBA(hex: 0x55555B), RGBA(hex: 0x1C1C1E)]
        case .snow: [RGBA(hex: 0xFFFFFF), RGBA(hex: 0xE6E3DE)]
        }
    }
}

/// The canvas shape. `auto` follows the device plus padding.
public enum CaptureAspect: String, CaseIterable, Identifiable, Sendable {
    case auto, square, portrait, landscape, story
    public var id: Self { self }

    /// Width divided by height.
    public var ratio: CGFloat? {
        switch self {
        case .auto: nil
        case .square: 1
        case .portrait: 4.0 / 5
        case .landscape: 16.0 / 9
        case .story: 9.0 / 16
        }
    }
}
