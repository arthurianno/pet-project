import SwiftUI

struct AddExpenseCategorySection: View {
    @Binding var categoryRawValue: String

    var body: some View {
        Section("Category") {
            Picker("Category", selection: $categoryRawValue) {
                ForEach(ExpenseCategory.allCases) { category in
                    Text(LocalizedStringKey(category.rawValue)).tag(category.rawValue)
                }
            }
        }
    }
}
