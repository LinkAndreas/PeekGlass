import SwiftUI

/// A calm, centered message on the device screen.
struct StatusMessage: View {
    let symbol: String?
    let title: String
    let detail: String?
    var dimmed = false
    var retry: (() -> Void)?

    var body: some View {
        VStack(spacing: 10) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(.bottom, 4)
            } else {
                ProgressView()
                    .controlSize(.regular)
                    .tint(.white)
                    .padding(.bottom, 4)
            }
            Text(title)
                .font(.system(.headline, design: .rounded))
                .foregroundStyle(.white)
            if let detail {
                Text(detail)
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.6))
            }
            if let retry {
                Button("Try Again", action: retry)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
                    .padding(.top, 6)
            }
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black.opacity(dimmed ? 0.6 : 1))
        .allowsHitTesting(retry != nil)
        .accessibilityElement(children: .combine)
        .environment(\.colorScheme, .dark)
    }
}
