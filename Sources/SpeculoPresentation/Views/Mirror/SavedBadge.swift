import SwiftUI
import SpeculoDomain

/// "Saved to Desktop" confirmation; clicking it shows the file in Finder.
struct SavedBadge: View {
    let notice: SavedNotice
    let reveal: () -> Void

    var body: some View {
        Button(action: reveal) {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(Brand.amberLight)
                Text(notice.text)
                if notice.url != nil {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white.opacity(0.6))
                }
            }
            .font(.caption.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.black.opacity(0.7), in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(notice.url == nil)
        .help(notice.url == nil ? "" : "Show in Finder")
        .accessibilityLabel(notice.url == nil ? notice.text : "\(notice.text). Show in Finder")
    }
}
