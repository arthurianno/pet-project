//
//  SettingsBudgetSheetView.swift
//  Family Helper
//
//  Created by Артур on 20.02.2026.
//

import Foundation
import SwiftUI

struct SettingsBudgetSheetView: View {
    @Binding var budgetText: String
    @Binding var currencyCode: String
    @Binding var monthStart: Date

    let monthSpent: Double
    let monthRemaining: Double
    let todayLimit: Double
    let validationMessage: String?
    let isSaveEnabled: Bool
    let onCancel: () -> Void
    let onSave: () -> Void

    private let currencies = ["RUB", "USD", "EUR"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Бюджет") {
                    TextField("Сумма", text: $budgetText)
                        .keyboardType(.decimalPad)
                    
                    Picker("Валюта", selection: $currencyCode) {
                        ForEach(currencies, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                    
                    DatePicker("Начало месяца", selection: $monthStart, displayedComponents: .date)
                    
                    if let validationMessage {
                        Text(validationMessage)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }

                Section("Превью расчета") {
                    HStack {
                        Text("Потрачено за месяц")
                        Spacer()
                        Text(formatMoney(monthSpent, code: currencyCode))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Остаток месяца")
                        Spacer()
                        Text(formatMoney(monthRemaining, code: currencyCode))
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        Text("Дневной лимит")
                        Spacer()
                        Text(formatMoney(todayLimit, code: currencyCode))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Изменить бюджет")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: onSave)
                        .disabled(!isSaveEnabled)
                }
            }
        }
    }
    private func formatMoney(_ value: Double, code: String) -> String {
        CurrencyFormatterService.string(from: value, code: code)
    }
}



#Preview("SettingsBudgetSheetView") {
    PreviewSettingsBudgetSheetHost()
}

private struct PreviewSettingsBudgetSheetHost: View {
    @State private var budgetText = "120000"
    @State private var currencyCode = "RUB"
    @State private var monthStart = Date()

    var body: some View {
        SettingsBudgetSheetView(
            budgetText: $budgetText,
            currencyCode: $currencyCode,
            monthStart: $monthStart,
            monthSpent: 42000,
            monthRemaining: 78000,
            todayLimit: 3200,
            validationMessage: nil,
            isSaveEnabled: true,
            onCancel: {},
            onSave: {}
        )
    }
}
