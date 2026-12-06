import SwiftUI
import ShowGlassDomain

/// The app icon's motif, drawn live: a Mac window and an iPhone leaning out of it.
/// The phone moves to tell the story of each screen.
struct BrandMark: View {
    enum Pose: Equatable {
        /// As in the app icon.
        case icon
        /// Away from the window, gently floating: waiting for a device.
        case waiting
        /// Upright against the window: connected.
        case docked
    }

    var pose: Pose = .icon
    var width: CGFloat = 132

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floating = false

    // Geometry from the 1024 pt icon canvas, relative to the window's top-left corner.
    private static let windowSize = CGSize(width: 724, height: 472)
    private static let phoneSize = CGSize(width: 256, height: 476)
    private static let canvas = CGSize(width: 724, height: 720)

    var body: some View {
        let s = width / Self.canvas.width
        let window = CGSize(width: Self.windowSize.width * s, height: Self.windowSize.height * s)
        let phone = CGSize(width: Self.phoneSize.width * s, height: Self.phoneSize.height * s)
        let bob: CGFloat = floating && pose == .waiting ? -5 : 0

        ZStack(alignment: .topLeading) {
            BrandWindowShape(size: window, scale: s)

            RoundedRectangle(cornerRadius: phone.width * 0.29, style: .continuous)
                .fill(Brand.phoneGradient)
                .overlay(RoundedRectangle(cornerRadius: phone.width * 0.29, style: .continuous)
                    .strokeBorder(.white.opacity(0.35), lineWidth: max(0.5, s * 4)))
                .frame(width: phone.width, height: phone.height)
                .shadow(color: Brand.burgundy.opacity(0.35), radius: 24 * s, y: 14 * s)
                .rotationEffect(.degrees(rotation))
                .offset(x: phoneOrigin.x * s, y: phoneOrigin.y * s + bob)
        }
        .frame(width: width, height: Self.canvas.height * s, alignment: .topLeading)
        .animation(.spring(duration: 0.7, bounce: 0.3), value: pose)
        .animation(reduceMotion ? nil : .easeInOut(duration: 1.6).repeatForever(), value: floating)
        .onAppear { floating = !reduceMotion }
        .accessibilityHidden(true)
    }

    private var rotation: Double {
        switch pose {
        case .icon: 10
        case .waiting: 16
        case .docked: 0
        }
    }

    private var phoneOrigin: CGPoint {
        switch pose {
        case .icon: CGPoint(x: 428, y: 228)
        case .waiting: CGPoint(x: 500, y: 252)
        case .docked: CGPoint(x: 410, y: 196)
        }
    }
}
