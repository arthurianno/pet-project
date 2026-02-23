//
//  BudgetRepository.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation

protocol BudgetRepository {
    func ensureSettingsExists() throws
    func updateMonthlyBudget(_ value: Double, currencyCode: String, monthStart: Date) throws
    func resetMonthStartToCurrentMonth() throws
    func addExpense(amount: Double, date: Date, category: String, note: String?) throws
    func delete(expenses: [Expense]) throws
    func fetchCurrentMonthExpenses() throws -> [Expense]
}
