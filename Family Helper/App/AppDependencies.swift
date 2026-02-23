import Foundation
import SwiftUI

struct AppDependencies {
    let budgetUseCases: BudgetUseCases
    let receiptParsingUseCase: ReceiptParsingUseCase

    init(container: AppContainer) {
        self.budgetUseCases = container.budgetUseCases
        self.receiptParsingUseCase = container.receiptParsingUseCase
    }

    init(
        budgetUseCases: BudgetUseCases,
        receiptParsingUseCase: ReceiptParsingUseCase
    ) {
        self.budgetUseCases = budgetUseCases
        self.receiptParsingUseCase = receiptParsingUseCase
    }
}

private struct AppDependenciesKey: EnvironmentKey {
    static let defaultValue: AppDependencies = .preview
}

extension EnvironmentValues {
    var appDependencies: AppDependencies {
        get { self[AppDependenciesKey.self] }
        set { self[AppDependenciesKey.self] = newValue }
    }
}

extension AppDependencies {
    static var preview: AppDependencies {
        AppDependencies(
            budgetUseCases: BudgetUseCases(repository: PreviewBudgetRepository()),
            receiptParsingUseCase: ReceiptParsingUseCase()
        )
    }
}

private struct PreviewBudgetRepository: BudgetRepository {
    func updateMonthlyBudget(_ value: Double, currencyCode: String, monthStart: Date) throws {}
    func saveMonthlyBudget(_ value: Double) throws {}
    func ensureSettingsExists() throws {}
    func updateMonthlyBudget(_ value: Double, monthStart: Date) throws {}
    func resetMonthStartToCurrentMonth() throws {}
    func addExpense(amount: Double, date: Date, category: String, note: String?) throws {}
    func delete(expenses: [Expense]) throws {}
    func fetchCurrentMonthExpenses() throws -> [Expense] { [] }
}
