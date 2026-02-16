//
//  BudgetSummary.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation

struct BudgetSummary {
    let monthStart: Date
    let monthEnd: Date
    let monthExpenses: [Expense]
    let monthSpent: Double
    let daysRemaining: Int
    let rawMonthRemaining: Double
    let todayLimit: Double
    let todaySpent: Double
    let dailyBalance: Double

    var isOverDaily: Bool { dailyBalance < 0 }
    var isOverMonth: Bool { rawMonthRemaining < 0 }

    static func make(
        settings: BudgetSettings,
        expenses: [Expense],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> BudgetSummary {
        let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: settings.monthStart)
        ) ?? settings.monthStart
        let monthEnd = calendar.date(byAdding: DateComponents(month: 1), to: monthStart) ?? monthStart
        let monthExpenses = expenses.filter { $0.date >= monthStart && $0.date < monthEnd }
        let monthSpent = monthExpenses.reduce(0) { $0 + $1.amount }

        let start = calendar.startOfDay(for: now)
        let end = calendar.startOfDay(for: monthEnd)
        let daysToMonthEnd = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        let daysRemaining = max(1, daysToMonthEnd + 1)

        let rawMonthRemaining = settings.monthlyBudget - monthSpent
        let safeRemainingForPlanning = max(0, rawMonthRemaining)
        let todayLimit = safeRemainingForPlanning / Double(daysRemaining)

        let todayStart = calendar.startOfDay(for: now)
        let tomorrowStart = calendar.date(byAdding: .day, value: 1, to: todayStart) ?? now
        let todaySpent = monthExpenses
            .filter { $0.date >= todayStart && $0.date < tomorrowStart }
            .reduce(0) { $0 + $1.amount }

        let dailyBalance = todayLimit - todaySpent

        return BudgetSummary(
            monthStart: monthStart,
            monthEnd: monthEnd,
            monthExpenses: monthExpenses,
            monthSpent: monthSpent,
            daysRemaining: daysRemaining,
            rawMonthRemaining: rawMonthRemaining,
            todayLimit: todayLimit,
            todaySpent: todaySpent,
            dailyBalance: dailyBalance
        )
    }
}
