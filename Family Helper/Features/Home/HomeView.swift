//
//  HomeView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.appDependencies) private var dependencies
    @Query private var settings: [BudgetSettings]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @AppStorage(AppFlowState.crisisPlanKey) private var storedCrisisPlanData = Data()

    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        content
            .onAppear {
                viewModel.onAppear()
            }
            .task(id: refreshKey) {
                viewModel.bind(dependencies: dependencies)
                viewModel.refresh(
                    settings: settings.first,
                    expenses: expenses,
                    crisisPlanData: storedCrisisPlanData
                )
            }
            .onChange(of: viewModel.pendingCrisisPlanData) { _, newValue in
                guard let newValue else { return }
                storedCrisisPlanData = newValue
                viewModel.consumePendingCrisisPlanData()
            }
            .alert(
                "Receipt details limited",
                isPresented: Binding(
                    get: { viewModel.showRemoteBlockAlert },
                    set: { newValue in
                        if !newValue {
                            viewModel.dismissRemoteAlert()
                        }
                    }
                )
            ) {
                Button("Close", role: .cancel) {}
            } message: {
                Text(viewModel.remoteBlockMessage)
            }
    }

    @ViewBuilder
    private var content: some View {
        if let state = viewModel.state {
            homeContent(state)
        } else {
            ProgressView("Loading settings...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func homeContent(_ state: HomeViewState) -> some View {
        ZStack {
            HomeBackgroundView()

            List {
                HomeHeaderCard(
                    viewModel: state.headerCard,
                    animateEntrance: viewModel.animateEntrance,
                    onOpenAdvancedChart: viewModel.presentAdvancedChartIfPossible
                )
                .modifier(EntranceAnimationModifier(isVisible: viewModel.animateEntrance, delay: 0.05, yOffset: 18, scale: 0.98))
                .listRowInsets(EdgeInsets(top: DS.Spacing.sm, leading: DS.Spacing.section, bottom: DS.Spacing.sm, trailing: DS.Spacing.section))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                if state.crisisStatusCard.isVisible {
                    HomeCrisisStatusCard(
                        viewModel: state.crisisStatusCard,
                        onOpenPlanner: viewModel.presentCrisisPlannerIfPossible,
                        onDisablePlan: viewModel.clearCrisisPlan
                    )
                    .modifier(EntranceAnimationModifier(isVisible: viewModel.animateEntrance, delay: 0.09, yOffset: 14))
                    .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                if let overdraftShieldCard = state.overdraftShieldCard {
                    HomeOverdraftShieldCard(
                        viewModel: overdraftShieldCard,
                        onOpenAdvancedChart: viewModel.presentAdvancedChartIfPossible
                    )
                    .modifier(EntranceAnimationModifier(isVisible: viewModel.animateEntrance, delay: 0.12, yOffset: 14))
                    .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                HomeStatsRow(viewModel: state.statsRow)
                    .modifier(EntranceAnimationModifier(isVisible: viewModel.animateEntrance, delay: 0.15, yOffset: 14))
                    .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                HomeActionRow(
                    onAddExpense: viewModel.presentAddExpenseIfPossible,
                    onScanReceipt: viewModel.presentScanReceiptIfPossible
                )
                .modifier(EntranceAnimationModifier(isVisible: viewModel.animateEntrance, delay: 0.21, yOffset: 10))
                .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.sm, trailing: DS.Spacing.section))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                HomeExpensesList(
                    viewModel: state.expensesList,
                    onDeleteExpenses: viewModel.delete(expenses:),
                    onOpenExpense: { expense in
                        viewModel.presentExpenseDetailsIfPossible(expense: expense)
                    }
                )
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .sheet(item: $viewModel.activeModal, onDismiss: viewModel.handleModalDismissed) { modal in
            switch modal {
            case let .addExpense(currencyCode):
                AddExpenseView(currencyCode: currencyCode)

            case .scanReceipt:
                ScannerSheetView(onResult: viewModel.handleScannedPayload)
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
                    .presentationBackground(.ultraThinMaterial)
                    .interactiveDismissDisabled(true)

            case let .advancedChart(payload):
                AdvancedChartView(
                    monthExpenses: payload.monthExpenses,
                    monthStart: payload.monthStart,
                    monthEnd: payload.monthEnd,
                    monthBudget: payload.monthBudget,
                    currencyCode: payload.currencyCode
                )
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)

            case let .expenseDetails(payload):
                DetailHomeExpenseItemView(
                    expense: payload.expense,
                    currencyCode: payload.currencyCode
                )
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)

            case let .crisisPlanner(payload):
                HomeCrisisPlannerSheet(
                    scenarios: payload.scenarios,
                    activePlan: payload.activePlan,
                    currencyCode: payload.currencyCode,
                    onApply: { scenario in
                        viewModel.applyCrisisScenario(scenario, monthStart: payload.monthStart)
                    },
                    onDisable: viewModel.clearCrisisPlan
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)
            }
        }
    }

    private var refreshKey: Int {
        viewModel.refreshKey(
            settings: settings.first,
            expenses: expenses,
            crisisPlanData: storedCrisisPlanData
        )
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

#Preview {
    HomeView()
}
