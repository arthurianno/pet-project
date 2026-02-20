//
//  AddExpenseView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftUI

struct AddExpenseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appDependencies) private var dependencies

    let currencyCode: String

    @StateObject private var viewModel = AddExpenseViewModel()

    var body: some View {
        NavigationStack {
            Form {
                AddExpenseAmountSection(amountText: $viewModel.amountText, currencyCode: currencyCode)
                AddExpenseCategorySection(categoryRawValue: $viewModel.categoryRawValue)
                AddExpenseNoteSection(note: $viewModel.note)
            }
            .navigationTitle("Add expense")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if viewModel.saveExpense() {
                            dismiss()
                        }
                    }
                        .disabled(!viewModel.isSaveEnabled)
                }
            }
        }
        .onAppear {
            viewModel.bind(dependencies: dependencies)
        }
    }
}

#Preview {
    AddExpenseView(currencyCode: "RUB")
}
