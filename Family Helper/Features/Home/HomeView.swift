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
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [BudgetSettings]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @AppStorage(AppFlowState.forceOnboardingKey) private var forceOnboarding = false

    @State private var showAdd = false
    @State private var showRecalculateDialog = false
    @State private var animateEntrance = false
    @State private var showRemoteBlockAlert = false
    @State private var remoteBlockReason: RemoteReceiptBlockReason?

    private var container: AppContainer {
        AppContainer(modelContext: modelContext)
    }

    var body: some View {
        NavigationStack {
            content
        }
        .onAppear {
            container.budgetUseCases.ensureSettingsExists()
            if !animateEntrance {
                animateEntrance = true
            }
        }
        .confirmationDialog(
            "Open monthly setup?",
            isPresented: $showRecalculateDialog,
            titleVisibility: .visible
        ) {
            Button("Open setup") {
                forceOnboarding = true
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You can update monthly budget and restart month calculations.")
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
        let usageRatio = monthlyBudget > 0 ? summary.monthSpent / monthlyBudget : 0
        let cappedUsage = min(max(usageRatio, 0), 1)
        let usagePercent = Int((usageRatio * 100).rounded())
        let weekPoints = HomeChartPointsBuilder.last7Days(from: summary.monthExpenses)

        return ZStack {
            HomeBackgroundView()

            VStack(spacing: DS.Spacing.xl) {
                HomeHeaderCard(
                    summary: summary,
                    usagePercent: usagePercent,
                    cappedUsage: cappedUsage,
                    weekPoints: weekPoints,
                    currencyCode: settings.currencyCode,
                    animateEntrance: animateEntrance
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.05, yOffset: 18, scale: 0.98))

                HomeStatsRow(summary: summary, monthlyBudget: monthlyBudget, currencyCode: settings.currencyCode)
                    .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.12, yOffset: 14))

                HomeActionRow(
                    monthStart: settings.monthStart,
                    onAddExpense: { showAdd = true },
                    onResetMonth: { container.budgetUseCases.resetCurrentMonth() },
                    onScanPayload: handleScannedPayload
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.18, yOffset: 10))

                HomeExpensesList(
                    summary: summary,
                    currencyCode: settings.currencyCode,
                    onDeleteExpenses: { container.budgetUseCases.delete(expenses: $0) }
                )
                .modifier(EntranceAnimationModifier(isVisible: animateEntrance, delay: 0.24, yOffset: 12))
            }
            .padding(.horizontal, DS.Spacing.section)
            .padding(.top, DS.Spacing.sm)
        }
        .sheet(isPresented: $showAdd) {
            AddExpenseView(currencyCode: settings.currencyCode)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Recalculate") {
                    showRecalculateDialog = true
                }
            }
        }
    }

    private func handleScannedPayload(_ payload: String) {
        Task { @MainActor in
            let outcome = await container.receiptParsingUseCase
                .parseScannedPayloadWithRemoteDetailsOutcome(payload)
            let parsed = outcome.parsed

            if let warning = outcome.warning {
                remoteBlockReason = warning.reason
                showRemoteBlockAlert = true
            }

            if let parsed {
                let saved = container.budgetUseCases.addExpense(from: parsed)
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
