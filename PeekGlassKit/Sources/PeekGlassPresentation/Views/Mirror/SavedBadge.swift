import SwiftUI
import PeekGlassDomain

/// "Saved to Pictures" confirmation; clicking it shows the file in Finder.
struct SavedBadge: View {
    let notice: SavedNotice
    let reveal: () -> Void

    var body: some View {
        Button(action: reveal) {
            HStack(spacing: 7) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Brand.amberLight)
                Text(notice.text)
                if notice.url != nil {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.white.opacity(0.7))
                }
            }
            .font(.system(.callout, design: .rounded, weight: .semibold))
            .foregroundStyle(.white)
            .lineLimit(1)
            .modifier(BadgeBackground())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        // Not disabled without a file: that would dim it. It just isn't clickable.
        .allowsHitTesting(notice.url != nil)
        .help(notice.url == nil ? "" : L10n.Notice.showInFinder)
        .accessibilityLabel(notice.url == nil ? notice.text : "\(notice.text). \(L10n.Notice.showInFinder)")
    }
}
