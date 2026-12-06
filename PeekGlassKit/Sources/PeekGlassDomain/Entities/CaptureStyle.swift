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

/// Curated gradients, top-left to bottom-right, in the order they're offered: light and warm,
/// then cool and dark. Raw values are stored, so cases may be added or reordered, never renamed.
public enum BackgroundPreset: String, CaseIterable, Identifiable, Sendable {
    case snow, peach, rose, berry, sunset, citrus, mint, forest
    case sky, ocean, aurora, lavender, plum, dusk, midnight, graphite
    public var id: Self { self }

    public var colors: [RGBA] {
        switch self {
        case .snow: [RGBA(hex: 0xFFFFFF), RGBA(hex: 0xE6E3DE)]
        case .peach: [RGBA(hex: 0xFFE3D3), RGBA(hex: 0xF7B4A7)]
        case .rose: [RGBA(hex: 0xFFD6E0), RGBA(hex: 0xE57FA2)]
        case .berry: [RGBA(hex: 0xF0607F), RGBA(hex: 0x8E1F43)]
        case .sunset: [RGBA(hex: 0xFFC870), RGBA(hex: 0xF2762C), RGBA(hex: 0xE5506F)]
        case .citrus: [RGBA(hex: 0xFFF27A), RGBA(hex: 0x5CC96B)]
        case .mint: [RGBA(hex: 0xA6EBCB), RGBA(hex: 0x2E9E8F)]
        case .forest: [RGBA(hex: 0x8CCB7A), RGBA(hex: 0x1D5A3A)]
        case .sky: [RGBA(hex: 0xD6EEFF), RGBA(hex: 0x7DB6F2)]
        case .ocean: [RGBA(hex: 0x5FB8FF), RGBA(hex: 0x1F4FC9)]
        case .aurora: [RGBA(hex: 0x45E3D3), RGBA(hex: 0x6A5ADF)]
        case .lavender: [RGBA(hex: 0xD3C4FA), RGBA(hex: 0x6E5BD8)]
        case .plum: [RGBA(hex: 0xB76CB8), RGBA(hex: 0x4A1B5E)]
        case .dusk: [RGBA(hex: 0xF08A8A), RGBA(hex: 0x6B4C9A), RGBA(hex: 0x23264F)]
        case .midnight: [RGBA(hex: 0x34427A), RGBA(hex: 0x0B0F24)]
        case .graphite: [RGBA(hex: 0x55555B), RGBA(hex: 0x1C1C1E)]
        }
    }
}

/// Curated solid colors: neutrals, then hues. Choosing one sets a `.color` background, so
/// they need nothing stored of their own.
public enum SolidPreset: String, CaseIterable, Identifiable, Sendable {
    case white, cloud, silver, gray, slate, graphite, charcoal, black
    case red, orange, yellow, green, teal, blue, indigo, pink
    public var id: Self { self }

    public var color: RGBA {
        switch self {
        case .white: RGBA(hex: 0xFFFFFF)
        case .cloud: RGBA(hex: 0xF2F2F7)
        case .silver: RGBA(hex: 0xD1D1D6)
        case .gray: RGBA(hex: 0x8E8E93)
        case .slate: RGBA(hex: 0x5A6577)
        case .graphite: RGBA(hex: 0x3A3A3C)
        case .charcoal: RGBA(hex: 0x1C1C1E)
        case .black: RGBA(hex: 0x000000)
        case .red: RGBA(hex: 0xFF453A)
        case .orange: RGBA(hex: 0xFF9F0A)
        case .yellow: RGBA(hex: 0xFFD60A)
        case .green: RGBA(hex: 0x30D158)
        case .teal: RGBA(hex: 0x40C8E0)
        case .blue: RGBA(hex: 0x0A84FF)
        case .indigo: RGBA(hex: 0x5E5CE6)
        case .pink: RGBA(hex: 0xFF375F)
        }
    }

    /// The preset with exactly this color, if any.
    public init?(_ color: RGBA) {
        guard let match = Self.allCases.first(where: { $0.color == color }) else { return nil }
        self = match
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
