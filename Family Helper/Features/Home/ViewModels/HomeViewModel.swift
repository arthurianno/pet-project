import Foundation
import Combine

struct HomeViewState {
    let summary: BudgetSummary
    let monthlyBudget: Double
    let activePlan: HomeCrisisPlan?
    let crisisScenarios: [HomeCrisisScenario]
    let currencyCode: String
    let headerCard: HomeHeaderCardViewModel
    let crisisStatusCard: HomeCrisisStatusCardViewModel
    let statsRow: HomeStatsRowViewModel
    let expensesList: HomeExpensesListViewModel
    let overdraftShieldCard: HomeOverdraftShieldCardViewModel?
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

    func refreshKey(settings: BudgetSettings?, expenses: [Expense], crisisPlanData: Data) -> Int {
        var hasher = Hasher()

        if let current = settings {
            hasher.combine(current.monthlyBudget)
            hasher.combine(current.currencyCode)
            hasher.combine(current.monthStart.timeIntervalSinceReferenceDate)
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

        hasher.combine(crisisPlanData)
        return hasher.finalize()
    }

    func refresh(settings: BudgetSettings?, expenses: [Expense], crisisPlanData: Data) {
        guard let settings else {
            state = nil
            return
        }

        state = HomePresentationBuilder.buildState(
            settings: settings,
            expenses: expenses,
            crisisPlanData: crisisPlanData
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

}
