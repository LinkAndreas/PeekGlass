import SwiftUI
import SpeculoDomain

/// Signal or airplane, Wi-Fi or the network's name, and the battery, as iOS shows them.
struct StatusBarIcons: View {
    let content: StatusBarOverride

    var body: some View {
        HStack(spacing: 5) {
            if content.airplaneMode {
                Image(systemName: "airplane")
            } else {
                Image(systemName: "cellularbars", variableValue: Double(content.cellularBars) / 4)
            }
            if content.showsWifi {
                Image(systemName: "wifi", variableValue: Double(content.wifiBars) / 3)
            } else if let label = content.networkLabel {
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
            }
            BatteryGlyph(level: content.batteryLevel, charging: content.charging,
                         isLow: content.batteryIsLow, showsPercentage: content.showsBatteryPercentage)
        }
        .font(.system(size: 14, weight: .semibold))
    }
}
