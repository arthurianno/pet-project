import SwiftUI

struct HomeActionRow: View {
    let onAddExpense: () -> Void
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
}

#Preview {
    HomeActionRow(
        onAddExpense: {},
        onScanPayload: {_ in}
    )
}
