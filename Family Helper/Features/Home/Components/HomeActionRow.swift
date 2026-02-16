import SwiftUI

struct HomeActionRow: View {
    let onAddExpense: () -> Void
    let onScanReceipt: () -> Void
    
    var body: some View {
        VStack(spacing: DS.Spacing.md) {
            HStack(spacing: DS.Spacing.md) {
                Button(action: onAddExpense) {
                    Label("Add expense", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DS.Spacing.md)
                }
                .buttonStyle(.borderedProminent)
            }

            Button(action: onScanReceipt) {
                Text("Scan receipt")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Spacing.md)
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview {
    HomeActionRow(
        onAddExpense: {},
        onScanReceipt: {}
    )
}
