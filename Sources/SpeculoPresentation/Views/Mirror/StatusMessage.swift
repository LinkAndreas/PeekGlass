import SwiftUI
import SpeculoDomain

/// A calm, centered message on the device screen. Its type scales with the screen, so it reads
/// as clearly on a large window as on a small one, like the device's own lock screen text.
struct StatusMessage: View {
    let symbol: String?
    let title: String
    let detail: String?
    var dimmed = false
    var retry: (() -> Void)?

    var body: some View {
        GeometryReader { proxy in
            // 1 at the width of a small window's screen; never smaller than the system's
            // regular sizes, and capped so a full-screen iPad doesn't shout.
            let unit = min(max(min(proxy.size.width, proxy.size.height * 0.6) / 300, 1), 2.4)
            VStack(spacing: 10 * unit) {
                if let symbol {
                    Image(systemName: symbol)
                        .font(.system(size: 34 * unit, weight: .medium))
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(Brand.amberLight)
                        .padding(.bottom, 4 * unit)
                } else {
                    ProgressView()
                        .controlSize(.regular)
                        .scaleEffect(unit)
                        .tint(Brand.amberLight)
                        .frame(height: 30 * unit)
                        .padding(.bottom, 4 * unit)
                }
                Text(title)
                    .font(.system(size: 21 * unit, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                if let detail {
                    Text(detail)
                        .font(.system(size: 15 * unit))
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let retry {
                    Button("Try Again", action: retry)
                        .buttonStyle(.borderedProminent)
                        .controlSize(unit > 1.4 ? .extraLarge : .large)
                        .padding(.top, 8 * unit)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24 * unit)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(StatusBackground(dimmed: dimmed))
        .tint(Brand.accent)
        .allowsHitTesting(retry != nil)
        .accessibilityElement(children: .combine)
        .environment(\.colorScheme, .dark)
    }
}
