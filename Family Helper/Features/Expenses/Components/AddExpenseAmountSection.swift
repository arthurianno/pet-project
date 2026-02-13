import SwiftUI

struct AddExpenseAmountSection: View {
    @Binding var amountText: String
    let currencyCode: String

    var body: some View {
        Section("Amount") {
            TextField("e.g. 100", text: $amountText)
                .keyboardType(.decimalPad)
            Text("Currency: \(currencyCode)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
