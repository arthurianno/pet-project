import SwiftUI

struct DetailHomeExpenseItemView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: DetailHomeExpenseItemViewModel

    init(expense: Expense, currencyCode: String) {
        _viewModel = StateObject(
            wrappedValue: DetailHomeExpenseItemViewModel(
                expense: expense,
                currencyCode: currencyCode
            )
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.xxl) {
                    DetailExpenseHeaderCard(viewModel: viewModel)

                    if viewModel.isReceipt {
                        DetailExpenseMerchantSection(viewModel: viewModel)
                        DetailExpenseProductsSection(viewModel: viewModel)
                        DetailExpenseTotalsSection(viewModel: viewModel)
                        DetailExpenseFiscalSection(viewModel: viewModel)
                    }

                    if let note = viewModel.genericNote {
                        DetailExpenseNoteSection(note: note)
                    }
                }
                .padding(.horizontal, DS.Spacing.section)
                .padding(.vertical, DS.Spacing.section)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Expense Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    let expense = Expense(
        amount: 202,
        date: Date(),
        category: "Groceries",
        note: """
        АКЦИОНЕРНОЕ ОБЩЕСТВО "ВКУСВИЛЛ"
        Магазин продуктов · г. Москва, Зеленоград
        Scanned receipt (QR) · items: 2
        [receipt_meta_v1]
        vat_total=18.36
        fn=7380440902515305
        fd=10542
        fp=2251247753
        items_count=2
        item=[M] Сыр Чечил|202.00|18.36
        item=Хлеб цельнозерновой|85.90|7.81
        """
    )

    return DetailHomeExpenseItemView(expense: expense, currencyCode: "RUB")
}
