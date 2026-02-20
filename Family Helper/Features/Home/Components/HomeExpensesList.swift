import SwiftUI

struct HomeExpensesList: View {
    @Environment(\.colorScheme) private var colorScheme

    let viewModel: HomeExpensesListViewModel
    let onDeleteExpenses: ([Expense]) -> Void
    let onOpenExpense: (Expense) -> Void

    var body: some View {
        Group {
            if viewModel.isEmpty {
                Section(viewModel.emptySectionTitle) {
                    Text(viewModel.emptyTitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
            } else {
                ForEach(viewModel.sections) { section in
                    Section {
                        ForEach(section.rows) { row in
                            expenseRow(row)
                        }
                        .onDelete { idx in
                            let toDelete = idx.map { section.rows[$0].expense }
                            onDeleteExpenses(toDelete)
                        }
                    } header: {
                        Text(section.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .textCase(nil)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func expenseRow(_ row: HomeExpensesListViewModel.Row) -> some View {
        HomeExpensesCard(
            viewModel: row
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
            onOpenExpense(row.expense)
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
