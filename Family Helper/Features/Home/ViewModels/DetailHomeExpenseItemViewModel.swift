import SwiftUI
import Combine

@MainActor
final class DetailHomeExpenseItemViewModel: ObservableObject {
    let expense: Expense
    let currencyCode: String
    @Published private(set) var receiptDetails: ExpenseReceiptDetails

    init(expense: Expense, currencyCode: String) {
        self.expense = expense
        self.currencyCode = currencyCode
        self.receiptDetails = ExpenseReceiptDetailsParser.parse(note: expense.note)
    }

    var isReceipt: Bool {
        receiptDetails.isReceipt
    }

    var categoryTitleKey: LocalizedStringKey {
        HomeCategoryStyle.titleKey(for: expense.category)
    }

    var categoryColor: Color {
        HomeCategoryStyle.color(for: expense.category)
    }

    var categoryIcon: String {
        HomeCategoryStyle.icon(for: expense.category)
    }

    var formattedDate: String {
        expense.date.formatted(date: .abbreviated, time: .shortened)
    }

    var formattedExpenseAmount: String {
        formattedAmount(expense.amount)
    }

    var merchant: String? {
        trimmed(receiptDetails.merchant)
    }

    var place: String? {
        trimmed(receiptDetails.place)
    }

    var address: String? {
        trimmed(receiptDetails.address)
    }

    var items: [ExpenseReceiptItem] {
        receiptDetails.items
    }

    var itemsCount: Int {
        receiptDetails.itemsCount
    }

    var vatTotal: Double? {
        receiptDetails.vatTotal
    }

    var fn: String? {
        trimmed(receiptDetails.fn)
    }

    var fd: String? {
        trimmed(receiptDetails.fd)
    }

    var fp: String? {
        trimmed(receiptDetails.fp)
    }

    var genericNote: String? {
        guard !isReceipt else { return nil }
        return trimmed(expense.note)
    }

    func formattedAmount(_ value: Double) -> String {
        CurrencyFormatterService.string(from: value, code: currencyCode)
    }

    private func trimmed(_ value: String?) -> String? {
        guard let value else { return nil }
        let result = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return result.isEmpty ? nil : result
    }
}
