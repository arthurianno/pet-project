//
//  SettingsView.swift
//  Family Helper
//
//  Created by Артур on 20.02.2026.
//

import Foundation
import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.appDependencies) private var dependencies
    @Query private var settings: [BudgetSettings]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]

    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        ZStack {
            HomeBackgroundView()

            List {
                if let state = viewModel.state {
                    SettingsThemeCard(selectedTheme: themeBinding)
                        .modifier(
                            EntranceAnimationModifier(
                                isVisible: viewModel.animateEntrance,
                                delay: 0.05,
                                yOffset: 18,
                                scale: 0.98
                            )
                        )
                        .listRowInsets(
                            EdgeInsets(
                                top: DS.Spacing.sm,
                                leading: DS.Spacing.section,
                                bottom: DS.Spacing.xs,
                                trailing: DS.Spacing.section
                            )
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)

                    SettingsFinanceCard(
                        budgetTitle: state.budgetRowTitle,
                        budgetValue: state.budgetRowValue,
                        onTapBudget: viewModel.presentBudgetSheet
                    )
                    .modifier(
                        EntranceAnimationModifier(
                            isVisible: viewModel.animateEntrance,
                            delay: 0.1,
                            yOffset: 14
                        )
                    )
                    .listRowInsets(
                        EdgeInsets(
                            top: DS.Spacing.xs,
                            leading: DS.Spacing.section,
                            bottom: DS.Spacing.sm,
                            trailing: DS.Spacing.section
                        )
                    )
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                } else {
                    ProgressView("Загрузка...")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .onAppear {
                viewModel.bind(dependencies: dependencies)
                viewModel.onAppear()
            }
            .task(id: refreshKey) {
                viewModel.refresh(settings: settings.first, expenses: expenses)
            }
            .sheet(isPresented: budgetSheetPresentedBinding) {
                if let sheet = viewModel.budgetSheet {
                    SettingsBudgetSheetView(
                        budgetText: budgetTextBinding,
                        currencyCode: currencyCodeBinding,
                        monthStart: monthStartBinding,
                        monthSpent: sheet.monthSpent,
                        monthRemaining: sheet.monthRemaining,
                        todayLimit: sheet.todayLimit,
                        validationMessage: sheet.validationMessage,
                        isSaveEnabled: sheet.isSaveEnabled,
                        onCancel: viewModel.dismissBudgetSheet,
                        onSave: viewModel.saveBudgetChanges
                    )
                }
            }
        }
    }

    private var refreshKey: Int {
        var hasher = Hasher()
        if let s = settings.first {
            hasher.combine(s.monthlyBudget)
            hasher.combine(s.currencyCode)
            hasher.combine(s.monthStart.timeIntervalSinceReferenceDate)
        } else {
            hasher.combine("no-settings")
        }
        for expense in expenses {
            hasher.combine(expense.id)
            hasher.combine(expense.amount)
            hasher.combine(expense.date.timeIntervalSinceReferenceDate)
            hasher.combine(expense.category)
            hasher.combine(expense.note ?? "")
        }
        return hasher.finalize()
    }

    private var themeBinding: Binding<SettingsTheme> {
        Binding(
            get: { viewModel.state?.theme ?? .system },
            set: { viewModel.selectTheme($0) }
        )
    }

    private var budgetSheetPresentedBinding: Binding<Bool> {
        Binding(
            get: { viewModel.budgetSheet != nil },
            set: { isPresented in
                if !isPresented { viewModel.dismissBudgetSheet() }
            }
        )
    }

    private var budgetTextBinding: Binding<String> {
        Binding(
            get: { viewModel.budgetSheet?.budgetText ?? "" },
            set: { viewModel.updateBudgetText($0) }
        )
    }

    private var currencyCodeBinding: Binding<String> {
        Binding(
            get: { viewModel.budgetSheet?.currencyCode ?? "RUB" },
            set: { viewModel.updateCurrencyCode($0) }
        )
    }

    private var monthStartBinding: Binding<Date> {
        Binding(
            get: { viewModel.budgetSheet?.monthStart ?? Date() },
            set: { viewModel.updateMonthStart($0) }
        )
    }
}

#Preview {
    SettingsView()
}

private struct EntranceAnimationModifier: ViewModifier {
    let isVisible: Bool
    let delay: Double
    let yOffset: CGFloat
    var scale: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : yOffset)
            .scaleEffect(isVisible ? 1 : scale)
            .animation(DS.Motion.entrance.delay(delay), value: isVisible)
    }
}
