import SwiftUI

struct HomeActionRow: View {
    let monthStart: Date
    let onAddExpense: () -> Void
    let onResetMonth: () -> Void
    let onScanPayload: (String) -> Void
    @State private var isScanReceiptPresented = false
    
    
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

            Button(action: { isScanReceiptPresented.toggle() }) {
                Text("Scan receipt")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Spacing.md)
            }
            .buttonStyle(.bordered)
            .sheet(isPresented: $isScanReceiptPresented) {
                ScannerSheetView(onResult: { payload in
                    onScanPayload(payload)
                })
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
                .presentationBackground(.ultraThinMaterial)
            }
            .interactiveDismissDisabled(true)

        }
    }

    private func startOfCurrentMonth() -> Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: Date())) ?? Date()
    }

    private func normalizedMonthStart(_ date: Date) -> Date {
        Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: date)) ?? date
    }
}

#Preview {
    HomeActionRow(
        monthStart: Date(),
        onAddExpense: {},
        onResetMonth: {},
        onScanPayload: {_ in}
    )
}
