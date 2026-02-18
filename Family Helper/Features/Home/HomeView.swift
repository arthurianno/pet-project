//
//  HomeView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftUI
import SwiftData
import UIKit

struct HomeView: View {
    @Environment(\.appDependencies) private var dependencies
    @Query private var settings: [BudgetSettings]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @AppStorage(AppFlowState.crisisPlanKey) private var storedCrisisPlanData = Data()

    @State private var activeModal: HomeModal?
    @State private var modalCooldownUntil = Date.distantPast
    @State private var animateEntrance = false
    @State private var showRemoteBlockAlert = false
    @State private var remoteBlockReason: RemoteReceiptBlockReason?

    var body: some View {
        content
        .onAppear {
            dependencies.budgetUseCases.ensureSettingsExists()
            if !animateEntrance {
                animateEntrance = true
            }
        }
        .alert("Receipt details limited", isPresented: $showRemoteBlockAlert) {
            Button("Close", role: .cancel) {}
        } message: {
            Text(remoteBlockMessage)
        }
    }

    @ViewBuilder
    private var content: some View {
        if let settings = settings.first {
            homeContent(settings)
        } else {
            ProgressView("Loading settings...")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func homeContent(_ settings: BudgetSettings) -> some View {
        let summary = BudgetSummary.make(settings: settings, expenses: expenses)
        let monthlyBudget = max(0, settings.monthlyBudget)
        let activePlan = activeCrisisPlan(monthStart: summary.monthStart)
        let effectiveTodayLimit = activePlan?.effectiveDailyLimit() ?? summary.todayLimit
        let effectiveDailyBalance = effectiveTodayLimit - summary.todaySpent
        let isOverDailyNow = effectiveDailyBalance < 0
        let crisisScenarios = HomeCrisisPlanner.buildScenarios(
            summary: summary,
            monthlyBudget: monthlyBudget,
            currentDailyLimit: effectiveTodayLimit
        )
        let usageRatio = monthlyBudget > 0 ? summary.monthSpent / monthlyBudget : 0
        let cappedUsage = min(max(usageRatio, 0), 1)
        let usagePercent = Int((usageRatio * 100).rounded())
        let weekPoints = HomeChartPointsBuilder.last7Days(from: summary.monthExpenses)
        let overdraftShield = OverdraftShieldPlanner.build(
            summary: summary,
            monthlyBudget: monthlyBudget,
            currentDailyLimit: activePlan?.effectiveDailyLimit()
        )
        let shouldShowOverdraftShield = overdraftShield?.hasAlert == true
            || (overdraftShield?.requiredDailyCut ?? 0) > 0.01

        return ZStack {
            HomeBackgroundView()

            List {
                HomeHeaderCard(
                    summary: summary,
                    displayedTodayLimit: effectiveTodayLimit,
                    displayedDailyBalance: effectiveDailyBalance,
                    isOverDailyNow: isOverDailyNow,
                    crisisModeTitle: activePlan?.mode.title,
                    usagePercent: usagePercent,
                    cappedUsage: cappedUsage,
                    weekPoints: weekPoints,
                    monthlyBudget: monthlyBudget,
                    currencyCode: settings.currencyCode,
                    animateEntrance: animateEntrance,
                    onOpenAdvancedChart: {
                        presentAdvancedChartIfPossible(
                            monthExpenses: summary.monthExpenses,
                            monthStart: summary.monthStart,
                            monthEnd: summary.monthEnd,
                            monthBudget: monthlyBudget,
                            currencyCode: settings.currencyCode
                        )
                    }
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.05, yOffset: 18, scale: 0.98))
                .listRowInsets(EdgeInsets(top: DS.Spacing.sm, leading: DS.Spacing.section, bottom: DS.Spacing.sm, trailing: DS.Spacing.section))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                HomeCrisisStatusCard(
                    activePlan: activePlan,
                    isOverDaily: isOverDailyNow,
                    deficit: abs(min(0, effectiveDailyBalance)),
                    currentDailyLimit: effectiveTodayLimit,
                    currencyCode: settings.currencyCode,
                    canOpenPlanner: !crisisScenarios.isEmpty,
                    onOpenPlanner: {
                        presentCrisisPlannerIfPossible(
                            scenarios: crisisScenarios,
                            activePlan: activePlan,
                            monthStart: summary.monthStart,
                            currencyCode: settings.currencyCode
                        )
                    },
                    onDisablePlan: clearCrisisPlan
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.09, yOffset: 14))
                .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                if shouldShowOverdraftShield, let overdraftShield {
                    HomeOverdraftShieldCard(
                        snapshot: overdraftShield,
                        currencyCode: settings.currencyCode,
                        onOpenAdvancedChart: {
                            presentAdvancedChartIfPossible(
                                monthExpenses: summary.monthExpenses,
                                monthStart: summary.monthStart,
                                monthEnd: summary.monthEnd,
                                monthBudget: monthlyBudget,
                                currencyCode: settings.currencyCode
                            )
                        }
                    )
                    .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.12, yOffset: 14))
                    .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                }

                HomeStatsRow(summary: summary, monthlyBudget: monthlyBudget, currencyCode: settings.currencyCode)
                    .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.15, yOffset: 14))
                    .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.xs, trailing: DS.Spacing.section))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)

                HomeActionRow(
                    onAddExpense: {
                        presentAddExpenseIfPossible(currencyCode: settings.currencyCode)
                    },
                    onScanReceipt: presentScanReceiptIfPossible
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.21, yOffset: 10))
                .listRowInsets(EdgeInsets(top: DS.Spacing.xs, leading: DS.Spacing.section, bottom: DS.Spacing.sm, trailing: DS.Spacing.section))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)

                HomeExpensesList(
                    summary: summary,
                    currencyCode: settings.currencyCode,
                    onDeleteExpenses: { dependencies.budgetUseCases.delete(expenses: $0) },
                    onOpenExpense: { expense in
                        presentExpenseDetailsIfPossible(expense: expense, currencyCode: settings.currencyCode)
                    }
                )
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .sheet(item: $activeModal, onDismiss: handleModalDismissed) { modal in
            switch modal {
            case let .addExpense(currencyCode):
                AddExpenseView(currencyCode: currencyCode)

            case .scanReceipt:
                ScannerSheetView(onResult: handleScannedPayload)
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
                        applyCrisisScenario(scenario, monthStart: payload.monthStart)
                    },
                    onDisable: clearCrisisPlan
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)
            }
        }
    }

    private func handleScannedPayload(_ payload: String) {
        Task { @MainActor in
            let outcome = await dependencies.receiptParsingUseCase
                .parseScannedPayloadWithRemoteDetailsOutcome(payload)
            let parsed = outcome.parsed

            if let warning = outcome.warning {
                remoteBlockReason = warning.reason
                showRemoteBlockAlert = true
            }

            if let parsed {
                let saved = dependencies.budgetUseCases.addExpense(from: parsed)
                if !saved {
                    print("Expense save failed for parsed receipt")
                }

                print("=== RECEIPT PARSED ===")
                print("source:", parsed.source)
                print("total:", parsed.totalAmount ?? -1)
                print("vat:", parsed.vatTotalAmount ?? -1)
                print("fn:", parsed.fiscalNumber ?? "-")
                print("fd:", parsed.fiscalDocumentNumber ?? "-")
                print("fp:", parsed.fiscalSign ?? "-")
                print("merchant:", parsed.merchantName ?? "-")
                print("place:", parsed.purchasePlace ?? "-")
                print("address:", parsed.merchantAddress ?? "-")
                print("items:", parsed.items.count)
            } else {
                print("Parse failed. payload:", payload)
            }
        }
    }

    private var remoteBlockMessage: String {
        guard let reason = remoteBlockReason else {
            return String(localized: "Disable VPN/proxy and try again to load full receipt details.")
        }

        switch reason {
        case .vpnTunnel:
            return String(localized: "Receipt API disabled because VPN tunnel is active.")
        case .proxyEnabled:
            return String(localized: "Receipt API disabled because system proxy/VPN filtering is active.")
        case .tlsFailureUnderTunnel:
            return String(localized: "A secure connection could not be established. This often happens with VPN/proxy.")
        }
    }

    private func activeCrisisPlan(monthStart: Date) -> HomeCrisisPlan? {
        guard !storedCrisisPlanData.isEmpty else { return nil }
        guard let plan = try? JSONDecoder().decode(HomeCrisisPlan.self, from: storedCrisisPlanData) else {
            return nil
        }

        guard plan.matches(monthStart: monthStart) else { return nil }
        return plan
    }

    private func applyCrisisScenario(_ scenario: HomeCrisisScenario, monthStart: Date) {
        let plan = HomeCrisisPlanner.plan(from: scenario, monthStart: monthStart)
        guard let data = try? JSONEncoder().encode(plan) else { return }
        storedCrisisPlanData = data
    }

    private func clearCrisisPlan() {
        storedCrisisPlanData = Data()
    }

    private func presentAddExpenseIfPossible(currencyCode: String) {
        presentModalIfPossible(.addExpense(currencyCode: currencyCode))
    }

    private func presentScanReceiptIfPossible() {
        presentModalIfPossible(.scanReceipt)
    }

    private func presentAdvancedChartIfPossible(
        monthExpenses: [Expense],
        monthStart: Date,
        monthEnd: Date,
        monthBudget: Double,
        currencyCode: String
    ) {
        presentModalIfPossible(
            .advancedChart(
                HomeAdvancedChartSheetPayload(
                    monthExpenses: monthExpenses,
                    monthStart: monthStart,
                    monthEnd: monthEnd,
                    monthBudget: monthBudget,
                    currencyCode: currencyCode
                )
            )
        )
    }

    private func presentExpenseDetailsIfPossible(expense: Expense, currencyCode: String) {
        presentModalIfPossible(
            .expenseDetails(
            HomeExpenseDetailsSheetPayload(
                expense: expense,
                currencyCode: currencyCode
            )
        ))
    }

    private func presentCrisisPlannerIfPossible(
        scenarios: [HomeCrisisScenario],
        activePlan: HomeCrisisPlan?,
        monthStart: Date,
        currencyCode: String
    ) {
        guard !scenarios.isEmpty else { return }
        presentModalIfPossible(.crisisPlanner(
            HomeCrisisSheetPayload(
                scenarios: scenarios,
                activePlan: activePlan,
                monthStart: monthStart,
                currencyCode: currencyCode
            )
        ))
    }

    private func presentModalIfPossible(_ modal: HomeModal) {
        guard activeModal == nil else { return }
        guard Date() >= modalCooldownUntil else { return }
        guard !isHostPresentationBusy else { return }
        activeModal = modal
    }

    private func handleModalDismissed() {
        modalCooldownUntil = Date().addingTimeInterval(0.35)
    }

    private var isHostPresentationBusy: Bool {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) else {
            return false
        }

        guard let root = scene.windows.first(where: \.isKeyWindow)?.rootViewController else {
            return false
        }

        let top = topViewController(from: root)
        return top.isBeingPresented || top.isBeingDismissed || top.presentedViewController != nil
    }

    private func topViewController(from root: UIViewController) -> UIViewController {
        var current = root
        while let presented = current.presentedViewController {
            current = presented
        }
        return current
    }
}

private struct HomeCrisisSheetPayload: Identifiable {
    let id = UUID()
    let scenarios: [HomeCrisisScenario]
    let activePlan: HomeCrisisPlan?
    let monthStart: Date
    let currencyCode: String
}

private struct HomeExpenseDetailsSheetPayload: Identifiable {
    let expense: Expense
    let currencyCode: String

    var id: UUID {
        expense.id
    }
}

private struct HomeAdvancedChartSheetPayload: Identifiable {
    let id = UUID()
    let monthExpenses: [Expense]
    let monthStart: Date
    let monthEnd: Date
    let monthBudget: Double
    let currencyCode: String
}

private enum HomeModal: Identifiable {
    case addExpense(currencyCode: String)
    case scanReceipt
    case advancedChart(HomeAdvancedChartSheetPayload)
    case expenseDetails(HomeExpenseDetailsSheetPayload)
    case crisisPlanner(HomeCrisisSheetPayload)

    var id: String {
        switch self {
        case let .addExpense(currencyCode):
            return "add-\(currencyCode)"
        case .scanReceipt:
            return "scan-receipt"
        case let .advancedChart(payload):
            return "advanced-chart-\(payload.id.uuidString)"
        case let .expenseDetails(payload):
            return "expense-\(payload.id.uuidString)"
        case let .crisisPlanner(payload):
            return "crisis-\(payload.id.uuidString)"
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

#Preview {
    HomeView()
}
