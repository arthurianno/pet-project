//
//  AddExpenseView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let currencyCode: String

    @State private var amountText: String = ""
    @State private var categoryRawValue: String = ExpenseCategory.other.rawValue
    @State private var note: String = ""

    private var container: AppContainer {
        AppContainer(modelContext: modelContext)
    }

    private var parsedAmount: Double? {
        let cleaned = amountText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    var body: some View {
        NavigationStack {
            Form {
                AddExpenseAmountSection(amountText: $amountText, currencyCode: currencyCode)
                AddExpenseCategorySection(categoryRawValue: $categoryRawValue)
                AddExpenseNoteSection(note: $note)
            }
            .navigationTitle("Add expense")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: saveExpense)
                        .disabled((parsedAmount ?? 0) <= 0)
                }
            }
        }
    }

    private func saveExpense() {
        guard let amount = parsedAmount, amount > 0 else { return }
        container.budgetUseCases.addExpense(amount: amount, category: categoryRawValue, note: note)
        dismiss()
    }
}

#Preview {
    AddExpenseView(currencyCode: "RUB")
}
