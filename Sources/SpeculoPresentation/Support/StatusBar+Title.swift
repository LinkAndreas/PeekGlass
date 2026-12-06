import SpeculoDomain

extension StatusBarNetwork {
    var title: String {
        switch self {
        case .wifi: "Wi‑Fi"
        case .none: "None"
        default: label ?? ""
        }
    }
}
