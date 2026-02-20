import SwiftUI

struct ScannerSheetView: View {
    @Environment(\.dismiss) private var dismiss

    let onResult: (String) -> Void

    @StateObject private var viewModel = ScannerSheetViewModel()

    var body: some View {
        VStack(spacing: DS.Spacing.lg) {
            ScannerHeaderView(
                title: viewModel.headerTitle,
                message: viewModel.headerMessage,
                onClose: dismiss.callAsFunction
            )
                .padding(.horizontal, DS.Spacing.section)
                .padding(.top, DS.Spacing.section)

            ScannerStatusChipView(
                title: viewModel.statusTitle,
                backgroundColor: viewModel.statusBackgroundColor,
                foregroundColor: viewModel.statusForegroundColor
            )

            ScannerCameraCardView(
                refreshID: viewModel.refreshID,
                onResult: { value in
                    if viewModel.handleCapturedValue(value, onResult: onResult) {
                        dismiss()
                    }
                },
                onError: viewModel.fail(with:)
            )
            .padding(.horizontal, DS.Spacing.section)
            .frame(maxHeight: .infinity)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            ScannerBottomBarView(
                showRetry: viewModel.shouldShowRetryButton,
                onClose: dismiss.callAsFunction,
                onRetry: viewModel.retry
            )
        }
    }
}
