import Foundation
import Combine
import SwiftUI

@MainActor
final class AdvancedChartViewModel: ObservableObject {
    @Published var period: AdvancedChartPeriod = .last7Days {
        didSet { rebuild() }
    }
    @Published var mode: AdvancedChartMode = .spending
    @Published var customStartDate: Date
    @Published var customEndDate: Date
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

        let lowerBound = calendar.startOfDay(for: monthStart)
        let upperBound = max(lowerBound, Self.maxSelectableDate(monthEnd: monthEnd, calendar: calendar))
        let defaultStart = max(lowerBound, calendar.date(byAdding: .day, value: -6, to: upperBound) ?? upperBound)
        self.customStartDate = defaultStart
        self.customEndDate = upperBound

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

    var isCustomRangeActive: Bool {
        period == .customRange
    }

    var customRangeBounds: ClosedRange<Date> {
        let lowerBound = calendar.startOfDay(for: monthStart)
        let upperBound = max(lowerBound, Self.maxSelectableDate(monthEnd: monthEnd, calendar: calendar))
        return lowerBound...upperBound
    }

    var customStartSelectionRange: ClosedRange<Date> {
        let bounds = customRangeBounds
        let end = min(max(calendar.startOfDay(for: customEndDate), bounds.lowerBound), bounds.upperBound)
        return bounds.lowerBound...end
    }

    var customEndSelectionRange: ClosedRange<Date> {
        let bounds = customRangeBounds
        let start = min(max(calendar.startOfDay(for: customStartDate), bounds.lowerBound), bounds.upperBound)
        return start...bounds.upperBound
    }

    var customRangeLabel: String {
        let formatter = DateIntervalFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        let normalized = normalizedCustomRange()
        return formatter.string(from: normalized.start, to: normalized.end)
    }

    var periodRangeLabel: String {
        let formatter = DateIntervalFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: snapshot.periodStart, to: snapshot.periodEnd)
    }

    var riskTitle: String {
        switch snapshot.insights.risk {
        case .safe:
            return String(localized: "Low risk")
        case .warning:
            return String(localized: "Watch spending")
        case .overspend:
            return String(localized: "Overspend risk")
        }
    }

    var riskColor: Color {
        switch snapshot.insights.risk {
        case .safe:
            return .green
        case .warning:
            return .orange
        case .overspend:
            return .red
        }
    }

    var peakDayText: String {
        guard let peak = snapshot.insights.peakDay else {
            return String(localized: "No data")
        }

        let dateText = peak.date.formatted(date: .abbreviated, time: .omitted)
        return "\(dateText) · \(amountText(peak.amount))"
    }

    var topCategoryText: String {
        guard let top = snapshot.insights.topCategory else {
            return String(localized: "No data")
        }
        let localizedCategory = localizedCategoryTitle(for: top.category)
        return "\(localizedCategory) · \(amountText(top.total))"
    }

    var topExpensesEmptyText: String {
        String(localized: "No expenses for selected period.")
    }

    func categoryShareText(_ share: Double) -> String {
        "\(Int((share * 100).rounded()))%"
    }

    func localizedCategoryTitle(for rawCategory: String) -> String {
        let key = ExpenseCategory.from(rawValue: rawCategory).rawValue
        return String(localized: String.LocalizationValue(key))
    }

    func amountText(_ value: Double) -> String {
        CurrencyFormatterService.string(from: value, code: currencyCode)
    }

    func applyCustomRange() {
        let normalized = normalizedCustomRange()
        customStartDate = normalized.start
        customEndDate = normalized.end
        period = .customRange
    }

    func rebuild() {
        let customRange = period == .customRange ? normalizedCustomRange() : nil
        snapshot = AdvancedChartDataBuilder.build(
            period: period,
            customRange: customRange,
            monthExpenses: monthExpenses,
            monthStart: monthStart,
            monthEnd: monthEnd,
            monthBudget: monthBudget,
            calendar: calendar
        )
    }

    private func normalizedCustomRange() -> AdvancedChartCustomRange {
        let bounds = customRangeBounds
        let rawStart = calendar.startOfDay(for: customStartDate)
        let rawEnd = calendar.startOfDay(for: customEndDate)
        let clampedStart = min(max(rawStart, bounds.lowerBound), bounds.upperBound)
        let clampedEnd = min(max(rawEnd, bounds.lowerBound), bounds.upperBound)
        return AdvancedChartCustomRange(
            start: min(clampedStart, clampedEnd),
            end: max(clampedStart, clampedEnd)
        )
    }

    private static func maxSelectableDate(
        monthEnd: Date,
        calendar: Calendar,
        now: Date = Date()
    ) -> Date {
        let today = calendar.startOfDay(for: now)
        let monthEndDay = calendar.startOfDay(for: monthEnd)
        let monthLastDay = calendar.date(byAdding: .day, value: -1, to: monthEndDay) ?? today
        return min(today, monthLastDay)
    }
}
