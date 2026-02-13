//
//  Models.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftData

@Model
final class BudgetSettings {
    var monthlyBudget: Double
    var currencyCode: String
    var monthStart: Date

    init(monthlyBudget: Double = 0,
         currencyCode: String = Locale.current.currency?.identifier ?? "EUR",
         monthStart: Date = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date()) {
        self.monthlyBudget = monthlyBudget
        self.currencyCode = currencyCode
        self.monthStart = monthStart
    }
}

@Model
final class Expense : Identifiable {
    var id: UUID
    var amount: Double
    var date: Date
    var category: String
    var note: String?

    init(id: UUID = UUID(),amount: Double, date: Date = Date(), category: String = "Other", note: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.note = note
    }
}
