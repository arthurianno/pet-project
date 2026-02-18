import Foundation
import Combine

struct HomeViewState {
    let summary: BudgetSummary
    let monthlyBudget: Double
    let activePlan: HomeCrisisPlan?
    let effectiveTodayLimit: Double
    let effectiveDailyBalance: Double
    let isOverDailyNow: Bool
    let crisisScenarios: [HomeCrisisScenario]
    let usagePercent: Int
    let cappedUsage: Double
    let weekPoints: [HomeDailySpendPoint]
    let overdraftShield: OverdraftShieldSnapshot?
    let shouldShowOverdraftShield: Bool
    let currencyCode: String

    var crisisModeTitle: String? {
        activePlan?.mode.title
    }
}

struct HomeCrisisSheetPayload: Identifiable {
    let id = UUID()
    let scenarios: [HomeCrisisScenario]
    let activePlan: HomeCrisisPlan?
    let monthStart: Date
    let currencyCode: String
}

struct HomeExpenseDetailsSheetPayload: Identifiable {
    let expense: Expense
    let currencyCode: String

    var id: UUID {
        expense.id
    }
}

struct HomeAdvancedChartSheetPayload: Identifiable {
    let id = UUID()
    let monthExpenses: [Expense]
    let monthStart: Date
    let monthEnd: Date
    let monthBudget: Double
    let currencyCode: String
}

enum HomeModal: Identifiable {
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

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var state: HomeViewState?
    @Published var activeModal: HomeModal?
    @Published private(set) var showRemoteBlockAlert = false
    @Published private(set) var remoteBlockReason: RemoteReceiptBlockReason?
    @Published private(set) var animateEntrance = false
    @Published private(set) var pendingCrisisPlanData: Data?

    private var dependencies: AppDependencies?
    private var modalCooldownUntil = Date.distantPast

    func bind(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func onAppear() {
        dependencies?.budgetUseCases.ensureSettingsExists()
        if !animateEntrance {
            animateEntrance = true
        }
    }

    func refresh(settings: BudgetSettings?, expenses: [Expense], crisisPlanData: Data) {
        guard let settings else {
            state = nil
            return
        }

        let summary = BudgetSummary.make(settings: settings, expenses: expenses)
        let monthlyBudget = max(0, settings.monthlyBudget)
        let activePlan = activeCrisisPlan(from: crisisPlanData, monthStart: summary.monthStart)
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

        state = HomeViewState(
            summary: summary,
            monthlyBudget: monthlyBudget,
            activePlan: activePlan,
            effectiveTodayLimit: effectiveTodayLimit,
            effectiveDailyBalance: effectiveDailyBalance,
            isOverDailyNow: isOverDailyNow,
            crisisScenarios: crisisScenarios,
            usagePercent: usagePercent,
            cappedUsage: cappedUsage,
            weekPoints: weekPoints,
            overdraftShield: overdraftShield,
            shouldShowOverdraftShield: shouldShowOverdraftShield,
            currencyCode: settings.currencyCode
        )
    }

    func handleScannedPayload(_ payload: String) {
        guard let dependencies else { return }

        Task { @MainActor in
            let outcome = await dependencies.receiptParsingUseCase
                .parseScannedPayloadWithRemoteDetailsOutcome(payload)
            let parsed = outcome.parsed

            if let warning = outcome.warning {
                remoteBlockReason = warning.reason
                showRemoteBlockAlert = true
            }

            if let parsed {
                _ = dependencies.budgetUseCases.addExpense(from: parsed)
            }
        }
    }

    func dismissRemoteAlert() {
        showRemoteBlockAlert = false
    }

    var remoteBlockMessage: String {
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

    func delete(expenses: [Expense]) {
        dependencies?.budgetUseCases.delete(expenses: expenses)
    }

    func presentAddExpenseIfPossible() {
        guard let state else { return }
        presentModalIfPossible(.addExpense(currencyCode: state.currencyCode))
    }

    func presentScanReceiptIfPossible() {
        presentModalIfPossible(.scanReceipt)
    }

    func presentAdvancedChartIfPossible() {
        guard let state else { return }

        presentModalIfPossible(
            .advancedChart(
                HomeAdvancedChartSheetPayload(
                    monthExpenses: state.summary.monthExpenses,
                    monthStart: state.summary.monthStart,
                    monthEnd: state.summary.monthEnd,
                    monthBudget: state.monthlyBudget,
                    currencyCode: state.currencyCode
                )
            )
        )
    }

    func presentExpenseDetailsIfPossible(expense: Expense) {
        guard let state else { return }

        presentModalIfPossible(
            .expenseDetails(
                HomeExpenseDetailsSheetPayload(
                    expense: expense,
                    currencyCode: state.currencyCode
                )
            )
        )
    }

    func presentCrisisPlannerIfPossible() {
        guard let state else { return }
        guard !state.crisisScenarios.isEmpty else { return }

        presentModalIfPossible(
            .crisisPlanner(
                HomeCrisisSheetPayload(
                    scenarios: state.crisisScenarios,
                    activePlan: state.activePlan,
                    monthStart: state.summary.monthStart,
                    currencyCode: state.currencyCode
                )
            )
        )
    }

    func applyCrisisScenario(_ scenario: HomeCrisisScenario, monthStart: Date) {
        let plan = HomeCrisisPlanner.plan(from: scenario, monthStart: monthStart)
        guard let data = try? JSONEncoder().encode(plan) else { return }
        pendingCrisisPlanData = data
    }

    func clearCrisisPlan() {
        pendingCrisisPlanData = Data()
    }

    func consumePendingCrisisPlanData() {
        pendingCrisisPlanData = nil
    }

    func handleModalDismissed() {
        modalCooldownUntil = Date().addingTimeInterval(0.35)
    }

    private func presentModalIfPossible(_ modal: HomeModal) {
        guard activeModal == nil else { return }
        guard Date() >= modalCooldownUntil else { return }
        activeModal = modal
    }

    private func activeCrisisPlan(from data: Data, monthStart: Date) -> HomeCrisisPlan? {
        guard !data.isEmpty else { return nil }
        guard let plan = try? JSONDecoder().decode(HomeCrisisPlan.self, from: data) else {
            return nil
        }
        guard plan.matches(monthStart: monthStart) else { return nil }
        return plan
    }
}
