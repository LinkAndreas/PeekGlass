import SwiftUI

/// Names what the preview shows. While the pointer rests on a choice, a “Previewing” badge
/// says it isn't chosen yet.
struct PreviewCaption: View {
    let text: String
    let isPreviewing: Bool

    var body: some View {
        HStack(spacing: 6) {
            if isPreviewing {
                Text(L10n.Settings.previewing)
                    .font(.caption2.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(Color.accentColor)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
                    .transition(.opacity)
            }
            Text(text)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .truncationMode(.middle)
        }
        .frame(width: PreviewColumn<EmptyView>.size.width, height: 20)
        .animation(.snappy(duration: 0.15), value: isPreviewing)
        .accessibilityElement(children: .combine)
    }
}
