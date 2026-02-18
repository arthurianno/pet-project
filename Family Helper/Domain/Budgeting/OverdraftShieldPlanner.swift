import Foundation

enum OverdraftShieldRiskLevel: Equatable {
    case safe
    case warning
    case critical
}

struct OverdraftShieldForecastPoint {
    let date: Date
    let projectedBalance: Double
}

struct OverdraftShieldCutSuggestion {
    let category: String
    let dailyCut: Double
    let share: Double
}

struct OverdraftShieldSnapshot {
    let horizonDays: Int
    let projectedDailySpend: Double
    let projectedOverdraftDate: Date?
    let projectedBalanceAtHorizon: Double
    let requiredDailyCut: Double
    let forecast: [OverdraftShieldForecastPoint]
    let cuts: [OverdraftShieldCutSuggestion]
    let riskLevel: OverdraftShieldRiskLevel

    var hasAlert: Bool {
        projectedOverdraftDate != nil
    }
}

enum OverdraftShieldPlanner {
    static func build(
        summary: BudgetSummary,
        monthlyBudget: Double,
        currentDailyLimit: Double? = nil,
        horizonDays: Int = 7,
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> OverdraftShieldSnapshot? {
        guard monthlyBudget > 0 else { return nil }

        let maxHorizon = max(1, min(7, summary.daysRemaining))
        let horizon = max(1, min(horizonDays, maxHorizon))
        let currentDay = calendar.startOfDay(for: now)

        let projectedDailySpend = projectedDailySpend(
            summary: summary,
            currentDailyLimit: currentDailyLimit,
            now: now,
            calendar: calendar
        )

        let baseBalance = summary.rawMonthRemaining
        var runningBalance = baseBalance
        var projectedOverdraftDate: Date? = baseBalance < 0 ? currentDay : nil
        var forecast: [OverdraftShieldForecastPoint] = []

        for offset in 1...horizon {
            let day = calendar.date(byAdding: .day, value: offset, to: currentDay) ?? currentDay
            runningBalance -= projectedDailySpend
            forecast.append(
                OverdraftShieldForecastPoint(
                    date: day,
                    projectedBalance: runningBalance
                )
            )

            if projectedOverdraftDate == nil, runningBalance < 0 {
                projectedOverdraftDate = day
            }
        }

        let projectedBalanceAtHorizon = forecast.last?.projectedBalance ?? baseBalance
        let deficitAtHorizon = max(0, -projectedBalanceAtHorizon)
        let requiredDailyCut = deficitAtHorizon / Double(horizon)
        let cuts = cutSuggestions(
            expenses: summary.monthExpenses,
            requiredDailyCut: requiredDailyCut,
            now: now,
            calendar: calendar
        )

        let riskLevel = riskLevel(
            projectedOverdraftDate: projectedOverdraftDate,
            now: currentDay,
            monthlyRemaining: summary.rawMonthRemaining,
            calendar: calendar
        )

        return OverdraftShieldSnapshot(
            horizonDays: horizon,
            projectedDailySpend: projectedDailySpend,
            projectedOverdraftDate: projectedOverdraftDate,
            projectedBalanceAtHorizon: projectedBalanceAtHorizon,
            requiredDailyCut: requiredDailyCut,
            forecast: forecast,
            cuts: cuts,
            riskLevel: riskLevel
        )
    }

    private static func projectedDailySpend(
        summary: BudgetSummary,
        currentDailyLimit: Double?,
        now: Date,
        calendar: Calendar
    ) -> Double {
        let monthStartDay = calendar.startOfDay(for: summary.monthStart)
        let currentDay = calendar.startOfDay(for: now)
        let elapsedDays = max(1, (calendar.dateComponents([.day], from: monthStartDay, to: currentDay).day ?? 0) + 1)
        let trailingWindow = min(7, elapsedDays)
        let trailingStart = calendar.date(byAdding: .day, value: -(trailingWindow - 1), to: currentDay) ?? currentDay
        let trailingEnd = calendar.date(byAdding: .day, value: 1, to: currentDay) ?? currentDay

        let trailingSpent = summary.monthExpenses
            .filter { $0.date >= trailingStart && $0.date < trailingEnd }
            .reduce(0) { $0 + $1.amount }
        let baselineFromTrailing = trailingSpent / Double(trailingWindow)

        let baselineFromMonth = summary.monthSpent / Double(elapsedDays)
        let baseline = max(0, baselineFromTrailing > 0 ? baselineFromTrailing : baselineFromMonth)

        guard let currentDailyLimit else {
            return baseline
        }

        return min(baseline, max(0, currentDailyLimit))
    }

    private static func cutSuggestions(
        expenses: [Expense],
        requiredDailyCut: Double,
        now: Date,
        calendar: Calendar
    ) -> [OverdraftShieldCutSuggestion] {
        guard requiredDailyCut > 0 else { return [] }

        let weightedCategories = categoryWeights(expenses: expenses, now: now, calendar: calendar)
        return weightedCategories
            .map { category, share in
                OverdraftShieldCutSuggestion(
                    category: category.rawValue,
                    dailyCut: requiredDailyCut * share,
                    share: share
                )
            }
            .sorted { $0.dailyCut > $1.dailyCut }
    }

    private static func categoryWeights(
        expenses: [Expense],
        now: Date,
        calendar: Calendar
    ) -> [(ExpenseCategory, Double)] {
        let currentDay = calendar.startOfDay(for: now)
        let trailingStart = calendar.date(byAdding: .day, value: -13, to: currentDay) ?? currentDay
        let trailingEnd = calendar.date(byAdding: .day, value: 1, to: currentDay) ?? currentDay
        let eligible = eligibleCutCategories

        var totals: [ExpenseCategory: Double] = [:]
        for expense in expenses where expense.date >= trailingStart && expense.date < trailingEnd {
            let category = ExpenseCategory.from(rawValue: expense.category)
            guard eligible.contains(category) else { continue }
            totals[category, default: 0] += expense.amount
        }

        let observedTotal = totals.values.reduce(0, +)
        if observedTotal > 0 {
            let observedWeights = eligible.compactMap { category -> (ExpenseCategory, Double)? in
                let value = totals[category, default: 0]
                guard value > 0 else { return nil }
                return (category, value / observedTotal)
            }

            if !observedWeights.isEmpty {
                return observedWeights
            }
        }

        return defaultCutWeights
    }

    private static func riskLevel(
        projectedOverdraftDate: Date?,
        now: Date,
        monthlyRemaining: Double,
        calendar: Calendar
    ) -> OverdraftShieldRiskLevel {
        guard let projectedOverdraftDate else { return .safe }
        if monthlyRemaining < 0 {
            return .critical
        }

        let days = max(
            0,
            calendar.dateComponents(
                [.day],
                from: calendar.startOfDay(for: now),
                to: calendar.startOfDay(for: projectedOverdraftDate)
            ).day ?? 0
        )

        return days <= 2 ? .critical : .warning
    }

    private static let eligibleCutCategories: [ExpenseCategory] = [
        .dining,
        .transport,
        .other,
        .groceries,
        .home
    ]

    private static let defaultCutWeights: [(ExpenseCategory, Double)] = [
        (.dining, 0.34),
        (.transport, 0.24),
        (.other, 0.20),
        (.groceries, 0.14),
        (.home, 0.08)
    ]
}
