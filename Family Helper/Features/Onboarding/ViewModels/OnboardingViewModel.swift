import Foundation
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var budgetText: String = ""

    let quickBudgetPresets: [Int] = [500, 1000, 2000, 3000]

    private var dependencies: AppDependencies?
    private var hasBootstrap = false

    var parsedBudget: Double? {
        let cleaned = budgetText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    var suggestedDailyBudget: Double {
        guard let parsedBudget else { return 0 }
        return parsedBudget / 30
    }

    func bind(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func bootstrap(settings: BudgetSettings?) {
        guard !hasBootstrap else { return }
        hasBootstrap = true

        guard budgetText.isEmpty, let settings else { return }
        budgetText = settings.monthlyBudget > 0 ? String(format: "%.0f", settings.monthlyBudget) : ""
    }

    func currencyCode(settings: BudgetSettings?) -> String {
        settings?.currencyCode ?? (Locale.current.currency?.identifier ?? "EUR")
    }

    func saveBudgetIfValid() {
        guard let parsedBudget, parsedBudget > 0 else { return }
        dependencies?.budgetUseCases.saveMonthlyBudget(parsedBudget)
    }
}
