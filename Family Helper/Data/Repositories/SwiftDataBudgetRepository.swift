//
//  SwiftDataBudgetRepository.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation
import SwiftData

struct SwiftDataBudgetRepository: BudgetRepository {
    private let modelContext: ModelContext
    private let calendar: Calendar

    init(modelContext: ModelContext, calendar: Calendar = .current) {
        self.modelContext = modelContext
        self.calendar = calendar
    }

    func ensureSettingsExists() throws {
        if try fetchSettings() == nil {
            modelContext.insert(BudgetSettings())
            try modelContext.save()
        }
    }
    
    func fetchCurrentMonthExpenses() throws -> [Expense] {
        let settings = try settingsOrCreate()
        let monthStart = settings.monthStart
        let monthEnd = calendar.date(byAdding: .month, value: 1, to: monthStart) ?? Date()
        let descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate { $0.date >= monthStart && $0.date < monthEnd },
            sortBy: [SortDescriptor(\Expense.date, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func updateMonthlyBudget(_ value: Double, currencyCode: String, monthStart: Date) throws {
        let settings = try settingsOrCreate()
        settings.monthlyBudget = value

        let normalizedCode = currencyCode
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        if !normalizedCode.isEmpty {
            settings.currencyCode = normalizedCode
        }

        settings.monthStart = normalizedMonthStart(monthStart)
        try modelContext.save()
    }


    func resetMonthStartToCurrentMonth() throws {
        let settings = try settingsOrCreate()
        settings.monthStart = startOfCurrentMonth()
        try modelContext.save()
    }

    func addExpense(amount: Double, date: Date, category: String, note: String?) throws {
        let expense = Expense(amount: amount, date: date, category: category, note: note)
        modelContext.insert(expense)
        try modelContext.save()
    }

    func delete(expenses: [Expense]) throws {
        for expense in expenses {
            modelContext.delete(expense)
        }
        try modelContext.save()
    }

    private func fetchSettings() throws -> BudgetSettings? {
        let descriptor = FetchDescriptor<BudgetSettings>()
        return try modelContext.fetch(descriptor).first
    }

    private func settingsOrCreate() throws -> BudgetSettings {
        if let existing = try fetchSettings() {
            return existing
        }

        let newSettings = BudgetSettings()
        modelContext.insert(newSettings)
        return newSettings
    }

    private func startOfCurrentMonth() -> Date {
        calendar.date(
            from: calendar.dateComponents([.year, .month], from: Date())
        ) ?? Date()
    }

    private func normalizedMonthStart(_ date: Date) -> Date {
        calendar.date(
            from: calendar.dateComponents([.year, .month], from: date)
        ) ?? date
    }
}
