import SwiftUI
import SpeculoDomain

/// The parts of a custom status bar: time, connection and battery.
struct StatusBarCustomSections: View {
    @Binding var statusBar: StatusBarOverride

    var body: some View {
        Section {
            TextField("Time", text: Binding(
                get: { statusBar.time },
                set: { statusBar.time = $0.isEmpty ? StatusBarOverride.defaultTime : $0 }
            ), prompt: Text(StatusBarOverride.defaultTime))
            .multilineTextAlignment(.trailing)
        }
        Section("Connection") {
            Toggle("Airplane Mode", isOn: $statusBar.airplaneMode)
            if !statusBar.airplaneMode {
                Picker("Cellular signal", selection: $statusBar.cellularBars) {
                    Text("No Service").tag(0)
                    ForEach(1...4, id: \.self) { bars in
                        Text(bars == 1 ? "1 Bar" : "\(bars) Bars").tag(bars)
                    }
                }
            }
            Picker("Network", selection: $statusBar.network) {
                ForEach(StatusBarNetwork.allCases) { network in
                    Text(network.title).tag(network)
                }
            }
            if statusBar.network == .wifi {
                Picker("Wi‑Fi signal", selection: $statusBar.wifiBars) {
                    ForEach(StatusBarOverride.wifiRange, id: \.self) { bars in
                        Text(bars == 1 ? "1 Bar" : "\(bars) Bars").tag(bars)
                    }
                }
            }
        }
        Section {
            LabeledContent("Level") {
                HStack(spacing: 12) {
                    Slider(value: Binding(
                        get: { Double(statusBar.batteryLevel) },
                        set: { statusBar.batteryLevel = Int($0.rounded()) }
                    ), in: 0...100)
                    .labelsHidden()
                    .frame(width: 180)
                    Text(statusBar.batteryLevel, format: .percent.scale(1))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .frame(width: 40, alignment: .trailing)
                }
            }
            Toggle("Charging", isOn: $statusBar.charging)
            Toggle("Show percentage", isOn: $statusBar.showsBatteryPercentage)
        } header: {
            Text("Battery")
        } footer: {
            HStack {
                Spacer()
                Button("Restore Defaults") { statusBar = StatusBarOverride() }
                    .disabled(statusBar == StatusBarOverride())
            }
        }
    }
}
