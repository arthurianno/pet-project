//
//  Family_HelperTests.swift
//  Family HelperTests
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import Testing
@testable import Family_Helper

struct BudgetSummaryTests {
    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        return value
    }

    @Test
    func marksDailyOverspendWhenTodaySpentExceedsLimit() {
        let monthStart = makeDate(2026, 1, 1)
        let now = makeDate(2026, 1, 10)

        let settings = BudgetSettings(monthlyBudget: 1000, currencyCode: "EUR", monthStart: monthStart)
        let expenses = [
            Expense(amount: 100, date: makeDate(2026, 1, 2), category: "Groceries"),
            Expense(amount: 80, date: makeDate(2026, 1, 10), category: "Dining"),
            Expense(amount: 50, date: makeDate(2026, 1, 10), category: "Transport")
        ]

        let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        #expect(summary.isOverDaily)
        #expect(summary.daysRemaining == 23)
        #expect(abs(summary.monthSpent - 230) < 0.001)
        #expect(abs(summary.rawMonthRemaining - 770) < 0.001)
        #expect(abs(summary.todayLimit - (770.0 / 23.0)) < 0.001)
    }

    @Test
    func marksMonthlyOverspendAndClampsTodayLimitToZero() {
        let monthStart = makeDate(2026, 1, 1)
        let now = makeDate(2026, 1, 6)

        let settings = BudgetSettings(monthlyBudget: 100, currencyCode: "EUR", monthStart: monthStart)
        let expenses = [
            Expense(amount: 120, date: makeDate(2026, 1, 5), category: "Home")
        ]

        let summary = BudgetSummary.make(settings: settings, expenses: expenses, now: now, calendar: calendar)

        #expect(summary.isOverMonth)
        #expect(abs(summary.rawMonthRemaining - (-20)) < 0.001)
        #expect(summary.todayLimit == 0)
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
