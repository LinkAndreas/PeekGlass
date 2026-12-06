import SwiftUI

/// Fixed window sizes for the device.
enum SizePreset: CaseIterable, Identifiable {
    /// Device pixels at half, three quarters or all of the Mac's pixels: 100% is pixel for pixel.
    case half, threeQuarters, actualPixels
    /// As large as the device is in your hand, using the display's physical size.
    case realWorld

    var id: Self { self }

    var title: String {
        switch self {
        case .half: 0.5.formatted(.percent)
        case .threeQuarters: 0.75.formatted(.percent)
        case .actualPixels: L10n.Size.actualPixels(1.0.formatted(.percent))
        case .realWorld: L10n.Size.realWorld
        }
    }

    var shortcut: KeyEquivalent {
        switch self {
        case .half: "1"
        case .threeQuarters: "2"
        case .actualPixels: "3"
        case .realWorld: "4"
        }
    }

    /// The share of the device's pixels shown per screen pixel, for the pixel-based presets.
    var pixelScale: CGFloat? {
        switch self {
        case .half: 0.5
        case .threeQuarters: 0.75
        case .actualPixels: 1
        case .realWorld: nil
        }
    }
}
