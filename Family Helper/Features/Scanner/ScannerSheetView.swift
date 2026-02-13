import SwiftUI

struct ScannerSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let onResult: (String) -> Void

    @StateObject private var viewModel = ScannerSheetViewModel()

    var body: some View {
        VStack(spacing: DS.Spacing.lg) {
            ScannerHeaderView(state: viewModel.state, onClose: close)
                .padding(.horizontal, DS.Spacing.section)
                .padding(.top, DS.Spacing.section)

            ScannerStatusChipView(state: viewModel.state)

            ScannerCameraCardView(
                refreshID: viewModel.refreshID,
                onResult: handleResult,
                onError: viewModel.fail(with:)
            )
            .padding(.horizontal, DS.Spacing.section)
            .frame(maxHeight: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            ScannerBottomBarView(
                state: viewModel.state,
                onClose: close,
                onRetry: viewModel.retry
            )
        }
    }

    private func handleResult(_ value: String) {
        guard let scannedValue = viewModel.capture(value) else { return }
        onResult(scannedValue)
        dismiss()
    }

    private func close() {
        dismiss()
    }
}
