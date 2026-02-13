import SwiftUI

struct HomeExpensesList: View {
    let summary: BudgetSummary
    let currencyCode: String
    let onDeleteExpenses: ([Expense]) -> Void
   
    @State private var selectedExpense: Expense?

    var body: some View {
        List {
            Section("This month") {
                ForEach(summary.monthExpenses) { expense in
                    HomeExpensesCard(expense: expense, isScannedReceipt: isScannedReceipt, trimmed: trimmed , currencyCode: currencyCode)
                        .onTapGesture{
                            selectedExpense = expense
                        }
                }
                .onDelete { idx in
                    let toDelete = idx.map { summary.monthExpenses[$0] }
                    onDeleteExpenses(toDelete)
                }
            }
        }
        .fullScreenCover(item: $selectedExpense) { expense in
            DetailHomeExpenseItemView(
                expense: expense,
                currencyCode: currencyCode
            )
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func trimmed(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func isScannedReceipt(_ expense: Expense) -> Bool {
        guard let note = trimmed(expense.note)?.lowercased() else { return false }
        return note.contains("scanned receipt")
    }
}

#Preview {
    let calendar = Calendar.current
    let now = Date()
    let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now

    let settings = BudgetSettings(
        monthlyBudget: 1200,
        currencyCode: "EUR",
        monthStart: monthStart
    )

    let expenses: [Expense] = [
        Expense(amount: 4.90,  date: calendar.date(byAdding: .hour, value: -2,  to: now)!, category: "Food",      note: "Coffee"),
        Expense(amount: 32.10, date: calendar.date(byAdding: .day,  value: -1,  to: now)!, category: "Groceries", note: "Scanned receipt: Albert Heijn"),
        Expense(amount: 12.00, date: calendar.date(byAdding: .day,  value: -3,  to: now)!, category: "Transport", note: "GVB"),
        Expense(amount: 79.99, date: calendar.date(byAdding: .day,  value: -6,  to: now)!, category: "Shopping",  note: "Shoes"),
        Expense(amount: 15.50, date: calendar.date(byAdding: .day,  value: -10, to: now)!, category: "Other",     note: nil)
    ]

    let summary = BudgetSummary.make(
        settings: settings,
        expenses: expenses,
        now: now,
        calendar: calendar
    )

    return HomeExpensesList(
        summary: summary,
        currencyCode: settings.currencyCode,
        onDeleteExpenses: { _ in }
    )
}
