import Foundation

enum ExpenseCategory: String, CaseIterable, Identifiable {
    case groceries = "Groceries"
    case dining = "Dining"
    case transport = "Transport"
    case home = "Home"
    case other = "Other"

    var id: String { rawValue }

    static func from(rawValue: String) -> ExpenseCategory {
        ExpenseCategory(rawValue: rawValue) ?? .other
    }
}
