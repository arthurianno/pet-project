import Foundation
import SwiftUI

struct HomeStatsRowViewModel {
    struct Item: Identifiable {
        let id: String
        let titleKey: LocalizedStringKey
        let amount: Double
        let amountText: String
        let systemImage: String
        let tint: Color
    }

    let items: [Item]

    init(summary: BudgetSummary, monthlyBudget: Double, currencyCode: String) {
        self.items = [
            Item(
                id: "spent",
                titleKey: "Spent",
                amount: summary.monthSpent,
                amountText: CurrencyFormatterService.string(from: summary.monthSpent, code: currencyCode),
                systemImage: "arrow.up.circle.fill",
                tint: .red
            ),
            Item(
                id: "budget",
                titleKey: "Budget",
                amount: monthlyBudget,
                amountText: CurrencyFormatterService.string(from: monthlyBudget, code: currencyCode),
                systemImage: "target",
                tint: .blue
            ),
            Item(
                id: "remaining",
                titleKey: "Remaining",
                amount: max(summary.rawMonthRemaining, 0),
                amountText: CurrencyFormatterService.string(from: max(summary.rawMonthRemaining, 0), code: currencyCode),
                systemImage: "leaf.fill",
                tint: .green
            )
        ]
    }
}
