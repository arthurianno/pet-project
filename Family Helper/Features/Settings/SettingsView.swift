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

    let onStartOver: () -> Void
    @State private var isNotificationEnable = false

    @StateObject private var viewModel : SettingsViewModel
    @State private var showStartOverOptions = false

    init(onStartOver: @escaping () -> Void = {},viewModel: SettingsViewModel) {
        self.onStartOver = onStartOver
        _viewModel = StateObject(wrappedValue: viewModel)
    }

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
                    
                    ResetOnboardingCard(
                        onReset: {
                            showStartOverOptions = true
                        }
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
                    
                    NotificationsCard(isNotificationsEnabled: $isNotificationEnable)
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
                        .onTapGesture {
                            isNotificationEnable.toggle()
                        }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                } else {
                    ProgressView("Загрузка...")
                        .frame(maxWidth: .infinity, alignment: .center)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .onAppear {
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
            .sheet(isPresented: $showStartOverOptions) {
                StartOverOptionsSheet(
                    onReconfigureBudget: {
                        handleStartOver(mode: .reconfigureBudget)
                    },
                    onCleanMonth: {
                        handleStartOver(mode: .cleanCurrentMonth)
                    },
                    onCancel: {
                        showStartOverOptions = false
                    }
                )
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)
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

    private func handleStartOver(mode: StartOverMode) {
        viewModel.startOver(mode: mode)
        showStartOverOptions = false
        DispatchQueue.main.async {
            onStartOver()
        }
    }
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
