/// What a custom status bar shows in captures, in place of the device's own.
public struct StatusBarOverride: Equatable, Sendable {
    public init(time: String = StatusBarOverride.defaultTime, airplaneMode: Bool = false,
                cellularBars: Int = 4, network: StatusBarNetwork = .wifi, wifiBars: Int = 3,
                batteryLevel: Int = 100, charging: Bool = false, showsBatteryPercentage: Bool = false) {
        self.time = time
        self.airplaneMode = airplaneMode
        self.cellularBars = Self.cellularRange.clamp(cellularBars)
        self.network = network
        self.wifiBars = Self.wifiRange.clamp(wifiBars)
        self.batteryLevel = Self.batteryRange.clamp(batteryLevel)
        self.charging = charging
        self.showsBatteryPercentage = showsBatteryPercentage
    }

    /// The time Apple shows in its own product pictures.
    public static let defaultTime = "9:41"

    public var time: String
    /// Shows the airplane instead of cellular signal; Wi-Fi can still be on.
    public var airplaneMode: Bool
    /// 0 (no service) … 4.
    public var cellularBars: Int { didSet { cellularBars = Self.cellularRange.clamp(cellularBars) } }
    public var network: StatusBarNetwork
    /// 1 … 3.
    public var wifiBars: Int { didSet { wifiBars = Self.wifiRange.clamp(wifiBars) } }
    /// 0 … 100.
    public var batteryLevel: Int { didSet { batteryLevel = Self.batteryRange.clamp(batteryLevel) } }
    public var charging: Bool
    public var showsBatteryPercentage: Bool

    public static let cellularRange = 0...4
    public static let wifiRange = 1...3
    public static let batteryRange = 0...100

    /// Whether cellular signal is drawn: not in airplane mode.
    public var showsCellular: Bool { !airplaneMode }
    /// The data label next to the signal ("5G"), when not on Wi-Fi and not in airplane mode.
    public var networkLabel: String? {
        airplaneMode || network == .wifi ? nil : network.label
    }
    public var showsWifi: Bool { network == .wifi }
    /// iOS turns the battery red at 20 % and below unless it is charging.
    public var batteryIsLow: Bool { !charging && batteryLevel <= 20 }
}

/// How the device is online.
public enum StatusBarNetwork: String, CaseIterable, Identifiable, Sendable {
    case wifi, fiveG, lte, fourG, threeG, none

    public var id: Self { self }

    /// The text iOS shows; `nil` for Wi-Fi (an icon) and none.
    public var label: String? {
        switch self {
        case .wifi, .none: nil
        case .fiveG: "5G"
        case .lte: "LTE"
        case .fourG: "4G"
        case .threeG: "3G"
        }
    }
}

extension ClosedRange where Bound == Int {
    func clamp(_ value: Int) -> Int { Swift.min(Swift.max(value, lowerBound), upperBound) }
}
