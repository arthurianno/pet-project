import Foundation
import Testing
@testable import Family_Helper

struct OverdraftShieldPlannerTests {
    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return value
    }

    @Test
    func detectsProjectedOverdraftAndBuildsCutPlan() {
        let monthStart = makeDate(2026, 1, 1)
        let now = makeDate(2026, 1, 20)
        let settings = BudgetSettings(monthlyBudget: 1000, currencyCode: "RUB", monthStart: monthStart)
        let expenses = [
            Expense(amount: 150, date: makeDate(2026, 1, 3), category: ExpenseCategory.home.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 14), category: ExpenseCategory.dining.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 15), category: ExpenseCategory.dining.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 16), category: ExpenseCategory.transport.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 17), category: ExpenseCategory.transport.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 18), category: ExpenseCategory.other.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 19), category: ExpenseCategory.groceries.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 20), category: ExpenseCategory.dining.rawValue)
        ]
        let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        let snapshot = OverdraftShieldPlanner.build(
            summary: summary,
            monthlyBudget: settings.monthlyBudget,
            horizonDays: 7,
            now: now,
            calendar: calendar
        )

        #expect(snapshot != nil)
        #expect(snapshot?.hasAlert == true)
        #expect(snapshot?.riskLevel == .critical)
        #expect(snapshot?.projectedOverdraftDate.map { calendar.isDate($0, inSameDayAs: makeDate(2026, 1, 22)) } == true)
        #expect((snapshot?.requiredDailyCut ?? 0) > 70)
        #expect(snapshot?.cuts.isEmpty == false)
    }

    @Test
    func staysSafeWhenBalanceCanSustainTrend() {
        let monthStart = makeDate(2026, 1, 1)
        let now = makeDate(2026, 1, 20)
        let settings = BudgetSettings(monthlyBudget: 3000, currencyCode: "RUB", monthStart: monthStart)
        let expenses = [
            Expense(amount: 500, date: makeDate(2026, 1, 2), category: ExpenseCategory.home.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 14), category: ExpenseCategory.groceries.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 15), category: ExpenseCategory.groceries.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 16), category: ExpenseCategory.transport.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 17), category: ExpenseCategory.dining.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 18), category: ExpenseCategory.other.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 19), category: ExpenseCategory.groceries.rawValue),
            Expense(amount: 50, date: makeDate(2026, 1, 20), category: ExpenseCategory.transport.rawValue)
        ]
        let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        let snapshot = OverdraftShieldPlanner.build(
            summary: summary,
            monthlyBudget: settings.monthlyBudget,
            horizonDays: 7,
            now: now,
            calendar: calendar
        )

        #expect(snapshot != nil)
        #expect(snapshot?.hasAlert == false)
        #expect(snapshot?.riskLevel == .safe)
        #expect(snapshot?.requiredDailyCut == 0)
        #expect(snapshot?.projectedOverdraftDate == nil)
    }

    @Test
    func appliesDailyLimitAsSpendingCapInProjection() {
        let monthStart = makeDate(2026, 1, 1)
        let now = makeDate(2026, 1, 20)
        let settings = BudgetSettings(monthlyBudget: 1000, currencyCode: "RUB", monthStart: monthStart)
        let expenses = [
            Expense(amount: 150, date: makeDate(2026, 1, 3), category: ExpenseCategory.home.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 14), category: ExpenseCategory.dining.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 15), category: ExpenseCategory.dining.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 16), category: ExpenseCategory.transport.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 17), category: ExpenseCategory.transport.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 18), category: ExpenseCategory.other.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 19), category: ExpenseCategory.groceries.rawValue),
            Expense(amount: 100, date: makeDate(2026, 1, 20), category: ExpenseCategory.dining.rawValue)
        ]
        let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        let snapshot = OverdraftShieldPlanner.build(
            summary: summary,
            monthlyBudget: settings.monthlyBudget,
            currentDailyLimit: 20,
            horizonDays: 7,
            now: now,
            calendar: calendar
        )

        #expect(snapshot != nil)
        #expect(snapshot?.projectedDailySpend == 20)
        #expect(snapshot?.hasAlert == false)
        #expect(snapshot?.riskLevel == .safe)
        #expect(snapshot?.requiredDailyCut == 0)
    }

    private func makeDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12
        components.minute = 0
        components.second = 0
        components.timeZone = TimeZone(secondsFromGMT: 0)

        return calendar.date(from: components) ?? Date()
    }
}
