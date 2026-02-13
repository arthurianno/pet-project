import SwiftUI

enum HomeCategoryStyle {
    static func color(for category: String) -> Color {
        switch ExpenseCategory.from(rawValue: category) {
        case .groceries: return .green
        case .dining: return .orange
        case .transport: return .blue
        case .home: return .teal
        case .other: return .gray
        }
    }

    static func icon(for category: String) -> String {
        switch ExpenseCategory.from(rawValue: category) {
        case .groceries: return "cart.fill"
        case .dining: return "fork.knife"
        case .transport: return "car.fill"
        case .home: return "house.fill"
        case .other: return "circle.grid.2x2.fill"
        }
    }

    static func titleKey(for category: String) -> LocalizedStringKey {
        LocalizedStringKey(ExpenseCategory.from(rawValue: category).rawValue)
    }
}
