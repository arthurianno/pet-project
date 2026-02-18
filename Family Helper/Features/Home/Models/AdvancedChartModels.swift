import Foundation
import SwiftUI

enum AdvancedChartPeriod: String, Identifiable {
    case today = "Today"
    case last7Days = "7D"
    case thisMonth = "Month"
    case customRange = "Custom"

    static var presetCases: [AdvancedChartPeriod] {
        [.today, .last7Days, .thisMonth]
    }

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today: return String(localized: "Today")
        case .last7Days: return String(localized: "Last 7 days")
        case .thisMonth: return String(localized: "This month")
        case .customRange: return String(localized: "Period")
        }
    }

    var controlTitle: String {
        switch self {
        case .today: return String(localized: "Today")
        case .last7Days: return String(localized: "Last 7 days")
        case .thisMonth: return String(localized: "Month")
        case .customRange: return String(localized: "Period")
        }
    }
}

struct AdvancedChartCustomRange {
    let start: Date
    let end: Date
}

enum AdvancedChartMode: String, CaseIterable, Identifiable {
    case spending = "Spending"
    case byCategory = "By category"
    case trend = "Trend"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .spending: return String(localized: "Spending")
        case .byCategory: return String(localized: "By category")
        case .trend: return String(localized: "Trend")
        }
    }
}

enum AdvancedBudgetRisk {
    case safe
    case warning
    case overspend

    var title: String {
        switch self {
        case .safe: return String(localized: "Low risk")
        case .warning: return String(localized: "Watch spending")
        case .overspend: return String(localized: "Overspend risk")
        }
    }

    var color: Color {
        switch self {
        case .safe: return .green
        case .warning: return .orange
        case .overspend: return .red
        }
    }
}

struct AdvancedChartPoint: Identifiable {
    let date: Date
    let amount: Double

    var id: Date { date }
}

struct AdvancedCategoryBreakdown: Identifiable {
    let category: String
    let total: Double
    let share: Double

    var id: String { category }

    var color: Color { HomeCategoryStyle.color(for: category) }
    var icon: String { HomeCategoryStyle.icon(for: category) }
    var titleKey: LocalizedStringKey { HomeCategoryStyle.titleKey(for: category) }
}

struct AdvancedChartMetrics {
    let spent: Double
    let averageDaily: Double
    let remainingMonth: Double
}

struct AdvancedChartInsights {
    let peakDay: AdvancedChartPoint?
    let topCategory: AdvancedCategoryBreakdown?
    let projectedMonthSpend: Double
    let projectedMonthBalance: Double
    let risk: AdvancedBudgetRisk
}

enum AdvancedChartState {
    case ready
    case empty
}

struct AdvancedChartSnapshot {
    let state: AdvancedChartState
    let periodStart: Date
    let periodEnd: Date
    let metrics: AdvancedChartMetrics
    let points: [AdvancedChartPoint]
    let categories: [AdvancedCategoryBreakdown]
    let topExpenses: [Expense]
    let insights: AdvancedChartInsights
}

enum AdvancedChartDataBuilder {
    static func build(
        period: AdvancedChartPeriod,
        customRange: AdvancedChartCustomRange? = nil,
        monthExpenses: [Expense],
        monthStart: Date,
        monthEnd: Date,
        monthBudget: Double,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> AdvancedChartSnapshot {
        let clampedNow = min(now, monthEnd)
        let monthSpent = monthExpenses.reduce(0) { $0 + $1.amount }

        let periodRange = makePeriodRange(
            period: period,
            customRange: customRange,
            monthStart: monthStart,
            monthEnd: monthEnd,
            now: clampedNow,
            calendar: calendar
        )

        let periodExpenses = monthExpenses
            .filter { $0.date >= periodRange.start && $0.date < periodRange.endExclusive }

        let points = makeDailyPoints(
            expenses: periodExpenses,
            start: periodRange.start,
            endInclusive: periodRange.endInclusive,
            calendar: calendar
        )

        let spent = periodExpenses.reduce(0) { $0 + $1.amount }
        let dayCount = max(1, points.count)
        let averageDaily = spent / Double(dayCount)
        let remainingMonth = monthBudget - monthSpent

        let categories = makeCategories(from: periodExpenses)
        let topExpenses = periodExpenses
            .sorted { $0.amount > $1.amount }
            .prefix(6)
            .map { $0 }

        let insights = makeInsights(
            points: points,
            categories: categories,
            monthSpent: monthSpent,
            monthBudget: monthBudget,
            monthStart: monthStart,
            monthEnd: monthEnd,
            now: clampedNow,
            calendar: calendar
        )

        return AdvancedChartSnapshot(
            state: periodExpenses.isEmpty ? .empty : .ready,
            periodStart: periodRange.start,
            periodEnd: periodRange.endInclusive,
            metrics: AdvancedChartMetrics(
                spent: spent,
                averageDaily: averageDaily,
                remainingMonth: remainingMonth
            ),
            points: points,
            categories: categories,
            topExpenses: topExpenses,
            insights: insights
        )
    }

    private static func makePeriodRange(
        period: AdvancedChartPeriod,
        customRange: AdvancedChartCustomRange?,
        monthStart: Date,
        monthEnd: Date,
        now: Date,
        calendar: Calendar
    ) -> (start: Date, endInclusive: Date, endExclusive: Date) {
        let monthStartDay = calendar.startOfDay(for: monthStart)
        let nowDay = calendar.startOfDay(for: now)
        let monthEndDay = calendar.startOfDay(for: monthEnd)
        let monthLastDay = calendar.date(byAdding: .day, value: -1, to: monthEndDay) ?? nowDay
        let defaultEndDay = min(nowDay, monthLastDay)

        let start: Date
        let endInclusive: Date
        switch period {
        case .today:
            start = defaultEndDay
            endInclusive = defaultEndDay
        case .last7Days:
            start = max(monthStartDay, calendar.date(byAdding: .day, value: -6, to: defaultEndDay) ?? defaultEndDay)
            endInclusive = defaultEndDay
        case .thisMonth:
            start = monthStartDay
            endInclusive = defaultEndDay
        case .customRange:
            let rawStart = customRange.map { calendar.startOfDay(for: $0.start) } ?? defaultEndDay
            let rawEnd = customRange.map { calendar.startOfDay(for: $0.end) } ?? defaultEndDay
            let orderedStart = min(rawStart, rawEnd)
            let orderedEnd = max(rawStart, rawEnd)
            start = min(max(orderedStart, monthStartDay), defaultEndDay)
            endInclusive = min(max(orderedEnd, start), defaultEndDay)
        }

        let endExclusive = calendar.date(byAdding: .day, value: 1, to: endInclusive) ?? endInclusive
        return (start, endInclusive, endExclusive)
    }

    private static func makeDailyPoints(
        expenses: [Expense],
        start: Date,
        endInclusive: Date,
        calendar: Calendar
    ) -> [AdvancedChartPoint] {
        let grouped = Dictionary(grouping: expenses) { calendar.startOfDay(for: $0.date) }
        var result: [AdvancedChartPoint] = []

        var day = start
        while day <= endInclusive {
            let amount = grouped[day]?.reduce(0) { $0 + $1.amount } ?? 0
            result.append(AdvancedChartPoint(date: day, amount: amount))
            day = calendar.date(byAdding: .day, value: 1, to: day) ?? day
            if day == result.last?.date { break }
        }

        return result
    }

    private static func makeCategories(from expenses: [Expense]) -> [AdvancedCategoryBreakdown] {
        let total = expenses.reduce(0) { $0 + $1.amount }
        guard total > 0 else { return [] }

        let grouped = Dictionary(grouping: expenses, by: \.category)
            .map { category, values in
                let sum = values.reduce(0) { $0 + $1.amount }
                return AdvancedCategoryBreakdown(
                    category: category,
                    total: sum,
                    share: sum / total
                )
            }

        return grouped.sorted { $0.total > $1.total }
    }

    private static func makeInsights(
        points: [AdvancedChartPoint],
        categories: [AdvancedCategoryBreakdown],
        monthSpent: Double,
        monthBudget: Double,
        monthStart: Date,
        monthEnd: Date,
        now: Date,
        calendar: Calendar
    ) -> AdvancedChartInsights {
        let peakDay = points.max { $0.amount < $1.amount }
        let topCategory = categories.first

        let monthStartDay = calendar.startOfDay(for: monthStart)
        let nowDay = calendar.startOfDay(for: now)
        let elapsedDays = max(1, (calendar.dateComponents([.day], from: monthStartDay, to: nowDay).day ?? 0) + 1)
        let totalDays = max(1, calendar.dateComponents([.day], from: monthStartDay, to: monthEnd).day ?? 1)

        let projected = (monthSpent / Double(elapsedDays)) * Double(totalDays)
        let projectedBalance = monthBudget - projected
        let risk = riskLevel(monthBudget: monthBudget, projectedBalance: projectedBalance)

        return AdvancedChartInsights(
            peakDay: peakDay?.amount ?? 0 > 0 ? peakDay : nil,
            topCategory: topCategory,
            projectedMonthSpend: projected,
            projectedMonthBalance: projectedBalance,
            risk: risk
        )
    }

    private static func riskLevel(monthBudget: Double, projectedBalance: Double) -> AdvancedBudgetRisk {
        if projectedBalance < 0 {
            return .overspend
        }

        if monthBudget <= 0 {
            return .warning
        }

        let margin = projectedBalance / monthBudget
        if margin < 0.10 {
            return .warning
        }

        return .safe
    }
}
