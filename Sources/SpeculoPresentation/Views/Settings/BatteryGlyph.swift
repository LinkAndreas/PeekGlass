import SwiftUI

/// The iOS battery: a rounded body filled to the level, green while charging and red when
/// low, with the percentage cut out of it when shown.
struct BatteryGlyph: View {
    let level: Int
    let charging: Bool
    let isLow: Bool
    let showsPercentage: Bool

    private var fill: Color { charging ? .green : isLow ? .red : .primary }
    private var fraction: CGFloat { CGFloat(level) / 100 }

    var body: some View {
        HStack(spacing: 1) {
            ZStack(alignment: .leading) {
                if showsPercentage {
                    RoundedRectangle(cornerRadius: 4, style: .continuous).fill(.primary.opacity(0.4))
                    Rectangle().fill(fill).frame(width: 25 * fraction)
                } else {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .strokeBorder(.primary.opacity(0.4), lineWidth: 1)
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(fill)
                        .frame(width: max(21 * fraction, level > 0 ? 1.5 : 0))
                        .padding(2)
                }
            }
            .frame(width: 25, height: 12.5)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
            .overlay {
                if showsPercentage {
                    Text("\(level)")
                        .font(.system(size: 10.5, weight: .bold))
                        .blendMode(.destinationOut)
                } else if charging {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9, weight: .heavy))
                }
            }
            .compositingGroup()
            UnevenRoundedRectangle(bottomTrailingRadius: 1, topTrailingRadius: 1)
                .fill(.primary.opacity(0.4))
                .frame(width: 1.5, height: 4)
        }
        .accessibilityLabel("Battery \(level) percent\(charging ? ", charging" : "")")
    }
}
