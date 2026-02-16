import SwiftUI

struct HomeExpensesList: View {
    @Environment(\.colorScheme) private var colorScheme

    let summary: BudgetSummary
    let currencyCode: String
    let onDeleteExpenses: ([Expense]) -> Void
    let onOpenExpense: (Expense) -> Void

    var body: some View {
        Group {
            if summary.monthExpenses.isEmpty {
                Section("This month") {
                    Text("No expenses this month")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            } else {
                ForEach(groupedExpenses, id: \.group.id) { grouped in
                    Section {
                        ForEach(grouped.expenses) { expense in
                            expenseRow(expense)
                        }
                        .onDelete { idx in
                            let toDelete = idx.map { grouped.expenses[$0] }
                            onDeleteExpenses(toDelete)
                        }
                    } header: {
                        Text(grouped.group.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .textCase(nil)
                    }
                }
            }
        }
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

    private var groupedExpenses: [(group: MonthExpenseGroup, expenses: [Expense])] {
        var today: [Expense] = []
        var yesterday: [Expense] = []
        var earlier: [Expense] = []

        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        let yesterdayStart = calendar.date(byAdding: .day, value: -1, to: todayStart) ?? todayStart

        for expense in summary.monthExpenses {
            let expenseDay = calendar.startOfDay(for: expense.date)

            if expenseDay >= todayStart {
                today.append(expense)
            } else if expenseDay >= yesterdayStart {
                yesterday.append(expense)
            } else {
                earlier.append(expense)
            }
        }

        return [
            (.today, today),
            (.yesterday, yesterday),
            (.earlierThisMonth, earlier)
        ].filter { !$0.expenses.isEmpty }
    }

    @ViewBuilder
    private func expenseRow(_ expense: Expense) -> some View {
        HomeExpensesCard(
            expense: expense,
            isScannedReceipt: isScannedReceipt,
            trimmed: trimmed,
            currencyCode: currencyCode
        )
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .strokeBorder(
                    .primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)),
                    lineWidth: 1
                )
        )
        .contentShape(Rectangle())
        .onTapGesture {
            onOpenExpense(expense)
        }
        .listRowInsets(
            EdgeInsets(
                top: DS.Spacing.xs,
                leading: DS.Spacing.section,
                bottom: DS.Spacing.xs,
                trailing: DS.Spacing.section
            )
        )
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

private enum MonthExpenseGroup: String, CaseIterable, Identifiable {
    case today = "Today"
    case yesterday = "Yesterday"
    case earlierThisMonth = "Earlier this month"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .today:
            return String(localized: "Today")
        case .yesterday:
            return String(localized: "Yesterday")
        case .earlierThisMonth:
            return String(localized: "Earlier this month")
        }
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
        onDeleteExpenses: { _ in },
        onOpenExpense: { _ in }
    )
}
