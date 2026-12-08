import SwiftUI

/// A symbol on a tile in the app icon's rose, like the icon's window.
struct AccessSymbol: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 36, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 92, height: 92)
            .background(Brand.windowGradient, in: .rect(cornerRadius: 24, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .strokeBorder(.white.opacity(0.25), lineWidth: 1)
            }
            .shadow(color: Brand.burgundy.opacity(0.3), radius: 16, y: 10)
    }
}
