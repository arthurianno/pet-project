import Foundation
import SwiftUI

struct HomeExpensesListViewModel {
    struct Row: Identifiable {
        let id: UUID
        let expense: Expense
        let categoryTitleKey: LocalizedStringKey
        let categoryColor: Color
        let categoryIcon: String
        let note: String?
        let dateText: String
        let amountText: String
        let isScannedReceipt: Bool
    }

    struct Section: Identifiable {
        let id: String
        let title: String
        let rows: [Row]
    }

    let emptySectionTitle: LocalizedStringKey = "This month"
    let emptyTitle: LocalizedStringKey = "No expenses this month"
    let sections: [Section]

    var isEmpty: Bool {
        sections.isEmpty
    }

    init(
        summary: BudgetSummary,
        currencyCode: String,
        now: Date = Date(),
        calendar: Calendar = .current
    ) {
        let grouped = Self.groupExpenses(summary.monthExpenses, now: now, calendar: calendar)
        self.sections = grouped
            .map { group, expenses in
                let rows = expenses.map { expense in
                    Row(
                        id: expense.id,
                        expense: expense,
                        categoryTitleKey: HomeCategoryStyle.titleKey(for: expense.category),
                        categoryColor: HomeCategoryStyle.color(for: expense.category),
                        categoryIcon: HomeCategoryStyle.icon(for: expense.category),
                        note: Self.trimmed(expense.note),
                        dateText: expense.date.formatted(date: .abbreviated, time: .shortened),
                        amountText: CurrencyFormatterService.string(from: expense.amount, code: currencyCode),
                        isScannedReceipt: Self.isScannedReceipt(expense)
                    )
                }
                return Section(
                    id: group.rawValue,
                    title: group.title,
                    rows: rows
                )
            }
            .filter { !$0.rows.isEmpty }
    }

    private static func groupExpenses(
        _ expenses: [Expense],
        now: Date,
        calendar: Calendar
    ) -> [(group: MonthExpenseGroup, expenses: [Expense])] {
        var today: [Expense] = []
        var yesterday: [Expense] = []
        var earlier: [Expense] = []

        let todayStart = calendar.startOfDay(for: now)
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart) ?? todayStart

        for expense in expenses {
            let expenseDay = calendar.startOfDay(for: expense.date)

            if expenseDay >= todayStart {
                today.append(expense)
            } else if expenseDay >= yesterdayStart {
                yesterday.append(expense)
            } else {
                earlier.append(expense)
            }
        }

        return [
            (.today, today),
            (.yesterday, yesterday),
            (.earlierThisMonth, earlier)
        ]
    }

    private static func trimmed(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private static func isScannedReceipt(_ expense: Expense) -> Bool {
        guard let note = trimmed(expense.note)?.lowercased() else { return false }
        return note.contains("scanned receipt")
    }

    private enum MonthExpenseGroup: String, CaseIterable {
        case today = "Today"
        case yesterday = "Yesterday"
        case earlierThisMonth = "Earlier this month"

        var title: String {
            switch self {
            case .today:
                return String(localized: "Today")
            case .yesterday:
                return String(localized: "Yesterday")
            case .earlierThisMonth:
                return String(localized: "Earlier this month")
            }
        }
    }
}
