import Foundation
import Combine

@MainActor
final class AddExpenseViewModel: ObservableObject {
    @Published var amountText: String = ""
    @Published var categoryRawValue: String = ExpenseCategory.other.rawValue
    @Published var note: String = ""

    private var dependencies: AppDependencies?

    var parsedAmount: Double? {
        let cleaned = amountText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    var isSaveEnabled: Bool {
        (parsedAmount ?? 0) > 0
    }

    func bind(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    @discardableResult
    func saveExpense() -> Bool {
        guard let amount = parsedAmount, amount > 0 else { return false }
        return dependencies?.budgetUseCases.addExpense(amount: amount, category: categoryRawValue, note: note) ?? false
    }
}
