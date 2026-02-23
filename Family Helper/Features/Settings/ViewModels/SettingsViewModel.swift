//
//  SettingsViewModel.swift
//  Family Helper
//
//  Created by Артур on 20.02.2026.
//

import Foundation
import SwiftUI
import Combine

enum SettingsTheme: String, CaseIterable, Identifiable {
    case system = "Системная"
    case light = "Светлая"
    case dark = "Темная"

    var id: String { rawValue }
}

struct SettingsViewState {
    let theme: SettingsTheme

    let monthlyBudgetValue: Double
    let currencyCode: String
    let monthStart: Date

    let monthSpent: Double
    let monthRemaining: Double
    let todayLimit: Double

    let budgetRowTitle: String
    let budgetRowValue: String
}

struct SettingsBudgetSheetState: Identifiable {
    let id = UUID()

    var budgetText: String
    var currencyCode: String
    var monthStart: Date

    var monthSpent: Double
    var monthRemaining: Double
    var todayLimit: Double

    var isSaveEnabled: Bool
    var validationMessage: String?
}

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published private(set) var state: SettingsViewState?
    @Published var budgetSheet: SettingsBudgetSheetState?
    @Published private(set) var showError = false
    @Published private(set) var errorMessage = ""
    @Published private(set) var animateEntrance = false

    //private var dependencies: AppDependencies?
    private var useCases: BudgetUseCases
    private let defaults = UserDefaults.standard
    private let themeKey = "settings.theme"
    private var currentMonthSpent: Double = 0
    private var currentDaysRemaining: Int = 30

    init(useCases: BudgetUseCases ){
        self.useCases = useCases
    }
    
    func onAppear() {
        useCases.ensureSettingsExists()
        if !animateEntrance {
            animateEntrance = true
        }
    }

    func refresh(settings: BudgetSettings?, expenses: [Expense]) {
        guard let settings else {
            state = nil
            return
        }

        let summary = BudgetSummary.make(settings: settings, expenses: expenses)
        let theme = loadTheme()
        currentMonthSpent = summary.monthSpent
        currentDaysRemaining = summary.daysRemaining

        state = SettingsViewState(
            theme: theme,
            monthlyBudgetValue: settings.monthlyBudget,
            currencyCode: settings.currencyCode,
            monthStart: settings.monthStart,
            monthSpent: summary.monthSpent,
            monthRemaining: summary.rawMonthRemaining,
            todayLimit: summary.todayLimit,
            budgetRowTitle: "Бюджет",
            budgetRowValue: CurrencyFormatterService.string(from: settings.monthlyBudget, code: settings.currencyCode)
        )
    }

    func selectTheme(_ theme: SettingsTheme) {
        defaults.set(theme.rawValue, forKey: themeKey)
        guard let old = state else { return }
        state = SettingsViewState(
            theme: theme,
            monthlyBudgetValue: old.monthlyBudgetValue,
            currencyCode: old.currencyCode,
            monthStart: old.monthStart,
            monthSpent: old.monthSpent,
            monthRemaining: old.monthRemaining,
            todayLimit: old.todayLimit,
            budgetRowTitle: old.budgetRowTitle,
            budgetRowValue: old.budgetRowValue
        )
    }

    func presentBudgetSheet() {
        guard let state else { return }
        budgetSheet = SettingsBudgetSheetState(
            budgetText: String(format: "%.0f", state.monthlyBudgetValue),
            currencyCode: state.currencyCode,
            monthStart: state.monthStart,
            monthSpent: state.monthSpent,
            monthRemaining: state.monthRemaining,
            todayLimit: state.todayLimit,
            isSaveEnabled: true,
            validationMessage: nil
        )
        revalidateSheet()
    }

    func dismissBudgetSheet() {
        budgetSheet = nil
    }

    func updateBudgetText(_ text: String) {
        guard var sheet = budgetSheet else { return }
        sheet.budgetText = text
        budgetSheet = sheet
        revalidateSheet()
    }

    func updateCurrencyCode(_ code: String) {
        guard var sheet = budgetSheet else { return }
        sheet.currencyCode = code
        budgetSheet = sheet
        revalidateSheet()
    }

    func updateMonthStart(_ date: Date) {
        guard var sheet = budgetSheet else { return }
        sheet.monthStart = date
        budgetSheet = sheet
        revalidateSheet()
    }

    func saveBudgetChanges() {
        guard let sheet = budgetSheet else { return }
        guard let amount = parseAmount(sheet.budgetText), amount > 0 else {
            showError = true
            errorMessage = "Введите корректный бюджет больше 0"
            return
        }

        let code = sheet.currencyCode.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        useCases.saveMonthlyBudget(amount, currencyCode: code, monthStart: sheet.monthStart)
        applyBudgetPreviewToState(amount, currencyCode: code, monthStart: sheet.monthStart)
        budgetSheet = nil
    }

    private func applyBudgetPreviewToState(_ amount: Double, currencyCode: String, monthStart: Date) {
        guard let state else { return }
        let daysRemaining = max(currentDaysRemaining, 1)
        let monthRemaining = amount - currentMonthSpent
        let todayLimit = max(0, monthRemaining) / Double(daysRemaining)

        self.state = SettingsViewState(
            theme: state.theme,
            monthlyBudgetValue: amount,
            currencyCode: currencyCode,
            monthStart: monthStart,
            monthSpent: currentMonthSpent,
            monthRemaining: monthRemaining,
            todayLimit: todayLimit,
            budgetRowTitle: state.budgetRowTitle,
            budgetRowValue: CurrencyFormatterService.string(from: amount, code: currencyCode)
        )
    }


    private func loadTheme() -> SettingsTheme {
        guard let raw = defaults.string(forKey: themeKey),
              let theme = SettingsTheme(rawValue: raw) else {
            return .system
        }
        return theme
    }

    private func parseAmount(_ text: String) -> Double? {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
    
    func startOver(mode: StartOverMode) {
        useCases.startOver(mode: mode)
        budgetSheet = nil
    }

    private func revalidateSheet() {
        guard var sheet = budgetSheet else { return }
        let amount = parseAmount(sheet.budgetText)
        let daysRemaining = max(currentDaysRemaining, 1)

        if amount == nil {
            sheet.isSaveEnabled = false
            sheet.validationMessage = "Введите число"
        } else if amount! <= 0 {
            sheet.isSaveEnabled = false
            sheet.validationMessage = "Бюджет должен быть больше 0"
        } else {
            sheet.isSaveEnabled = true
            sheet.validationMessage = nil
        }

        if let amount {
            let remaining = amount - currentMonthSpent
            sheet.monthSpent = currentMonthSpent
            sheet.monthRemaining = remaining
            sheet.todayLimit = max(0, remaining) / Double(daysRemaining)
        }

        budgetSheet = sheet
    }

    private func applyBudgetPreviewToState(_ amount: Double) {
        guard let state else { return }
        let daysRemaining = max(currentDaysRemaining, 1)
        let monthRemaining = amount - currentMonthSpent
        let todayLimit = max(0, monthRemaining) / Double(daysRemaining)

        self.state = SettingsViewState(
            theme: state.theme,
            monthlyBudgetValue: amount,
            currencyCode: state.currencyCode,
            monthStart: state.monthStart,
            monthSpent: currentMonthSpent,
            monthRemaining: monthRemaining,
            todayLimit: todayLimit,
            budgetRowTitle: state.budgetRowTitle,
            budgetRowValue: CurrencyFormatterService.string(from: amount, code: state.currencyCode)
        )
    }
}
