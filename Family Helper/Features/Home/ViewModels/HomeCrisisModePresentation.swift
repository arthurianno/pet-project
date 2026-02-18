import Foundation

extension HomeCrisisMode {
    var title: String {
        switch self {
        case .soft:
            return String(localized: "Soft")
        case .strict:
            return String(localized: "Strict")
        case .combo:
            return String(localized: "Combo")
        }
    }

    var subtitle: String {
        switch self {
        case .soft:
            return String(localized: "Spread overspend across the remaining month.")
        case .strict:
            return String(localized: "Recover overspend over the next 7 days.")
        case .combo:
            return String(localized: "Recover overspend and create a safety reserve.")
        }
    }
}
