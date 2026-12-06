import Foundation
import SpeculoDomain

/// The stored shape of `StatusBarOverride`. Names are stable; unknown values fall back to defaults.
struct StatusBarRecord: Codable {
    var time: String?
    var airplaneMode: Bool?
    var cellularBars: Int?
    var network: String?
    var wifiBars: Int?
    var batteryLevel: Int?
    var charging: Bool?
    var showsBatteryPercentage: Bool?

    init(_ bar: StatusBarOverride) {
        time = bar.time
        airplaneMode = bar.airplaneMode
        cellularBars = bar.cellularBars
        network = bar.network.rawValue
        wifiBars = bar.wifiBars
        batteryLevel = bar.batteryLevel
        charging = bar.charging
        showsBatteryPercentage = bar.showsBatteryPercentage
    }

    var statusBar: StatusBarOverride {
        var bar = StatusBarOverride()
        if let time, !time.isEmpty { bar.time = time }
        if let airplaneMode { bar.airplaneMode = airplaneMode }
        if let cellularBars { bar.cellularBars = cellularBars }
        if let network = network.flatMap(StatusBarNetwork.init(rawValue:)) { bar.network = network }
        if let wifiBars { bar.wifiBars = wifiBars }
        if let batteryLevel { bar.batteryLevel = batteryLevel }
        if let charging { bar.charging = charging }
        if let showsBatteryPercentage { bar.showsBatteryPercentage = showsBatteryPercentage }
        return bar
    }
}
