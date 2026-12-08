import AppKit
import SwiftUI

/// The app icon, as Apple's own setup screens show theirs. While waiting for a device it floats
/// gently, unless motion is reduced.
struct AppIconMark: View {
    var size: CGFloat = 150
    var floats = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false

    var body: some View {
        Image(nsImage: NSApp.applicationIconImage)
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .offset(y: isUp ? -5 : 0)
            .animation(.easeInOut(duration: 1.6).repeatForever(), value: isUp)
            .onAppear { isUp = floats && !reduceMotion }
            .accessibilityHidden(true)
    }
}
