import Foundation
import Combine
import SwiftUI

@MainActor
final class AdvancedChartViewModel: ObservableObject {
    @Published var period: AdvancedChartPeriod = .last7Days {
        didSet { rebuild() }
    }
    @Published var mode: AdvancedChartMode = .spending
    @Published private(set) var snapshot: AdvancedChartSnapshot

    let currencyCode: String

    private let monthExpenses: [Expense]
    private let monthStart: Date
    private let monthEnd: Date
    private let monthBudget: Double
    private let calendar: Calendar

    init(
        monthExpenses: [Expense],
        monthStart: Date,
        monthEnd: Date,
        monthBudget: Double,
        currencyCode: String,
        calendar: Calendar = .current
    ) {
        self.monthExpenses = monthExpenses
        self.monthStart = monthStart
        self.monthEnd = monthEnd
        self.monthBudget = monthBudget
        self.currencyCode = currencyCode
        self.calendar = calendar
        self.snapshot = AdvancedChartDataBuilder.build(
            period: .last7Days,
            monthExpenses: monthExpenses,
            monthStart: monthStart,
            monthEnd: monthEnd,
            monthBudget: monthBudget,
            calendar: calendar
        )
    }

    var periodTitle: String {
        period.title
    }

    var periodRangeLabel: String {
        let formatter = DateIntervalFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: snapshot.periodStart, to: snapshot.periodEnd)
    }

    var riskTitle: String {
        snapshot.insights.risk.title
    }

    func amountText(_ value: Double) -> String {
        CurrencyFormatterService.string(from: value, code: currencyCode)
    }

    func rebuild() {
        snapshot = AdvancedChartDataBuilder.build(
            period: period,
            monthExpenses: monthExpenses,
            monthStart: monthStart,
            monthEnd: monthEnd,
            monthBudget: monthBudget,
            calendar: calendar
        )
    }
}
