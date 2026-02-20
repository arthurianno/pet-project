import Foundation
import SwiftUI

struct HomeWeeklyMiniChartViewModel {
    struct Item: Identifiable {
        let id: Date
        let weekdayText: String
        let amount: Double
        let barHeight: CGFloat
        let animationDelay: Double
        let hasSpend: Bool
    }

    let currencyCode: String
    let titleKey: LocalizedStringKey = "Last 7 days"
    let totalAmount: Double
    let totalAmountText: String
    let items: [Item]

    init(
        points: [HomeDailySpendPoint],
        currencyCode: String
    ) {
        self.currencyCode = currencyCode
        let maxAmount = max(points.map(\.amount).max() ?? 0, 1)
        let totalAmount = points.reduce(0) { $0 + $1.amount }

        self.totalAmount = totalAmount
        self.totalAmountText = CurrencyFormatterService.string(from: totalAmount, code: currencyCode)
        self.items = points.enumerated().map { index, point in
            Item(
                id: point.id,
                weekdayText: point.date.formatted(.dateTime.weekday(.narrow)),
                amount: point.amount,
                barHeight: max(
                    DS.Size.miniChartBarMinHeight,
                    (point.amount / maxAmount) * DS.Size.miniChartBarMaxHeight
                ),
                animationDelay: 0.24 + Double(index) * 0.04,
                hasSpend: point.amount > 0
            )
        }
    }

    func barFillColor(isDarkMode: Bool, hasSpend: Bool) -> Color {
        if hasSpend {
            return Color.accentColor.opacity(isDarkMode ? 0.9 : 0.78)
        }

        return Color.secondary.opacity(isDarkMode ? 0.24 : 0.14)
    }
}
