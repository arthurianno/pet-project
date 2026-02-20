import SwiftUI

struct ScannerBottomBarView: View {
    let showRetry: Bool
    let onClose: () -> Void
    let onRetry: () -> Void

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            Button("Close", action: onClose)
                .buttonStyle(.bordered)

            if showRetry {
                Button("Retry", action: onRetry)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal, DS.Spacing.section)
        .padding(.top, DS.Spacing.sm)
        .padding(.bottom, DS.Spacing.xxl)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
    }
}
