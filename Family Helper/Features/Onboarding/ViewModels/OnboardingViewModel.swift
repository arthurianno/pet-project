import Foundation
import Combine

@MainActor
final class OnboardingViewModel: ObservableObject {
    @Published var budgetText: String = ""

    let quickBudgetPresets: [Int] = [500, 1000, 2000, 3000]

    private var useCases: BudgetUseCases
    private var hasBootstrap = false
    
    
    init(useCases: BudgetUseCases) {
            self.useCases = useCases
        }

    var parsedBudget: Double? {
        let cleaned = budgetText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    var suggestedDailyBudget: Double {
        guard let parsedBudget else { return 0 }
        return parsedBudget / 30
    }

    var isContinueEnabled: Bool {
        guard let parsedBudget else { return false }
        return parsedBudget > 0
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
    func continueTapped() {
        guard let v = Double(budgetText.replacingOccurrences(of: ",", with: ".")), v > 0 else { return }
        useCases.saveMonthlyBudget(v)
        }
}
