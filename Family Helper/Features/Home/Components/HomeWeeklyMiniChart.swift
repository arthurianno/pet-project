import SwiftUI

struct HomeWeeklyMiniChart: View {
    let viewModel: HomeWeeklyMiniChartViewModel
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text(viewModel.titleKey)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                AnimatedCurrencyText(value: viewModel.totalAmount, code: viewModel.currencyCode)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .animation(DS.Motion.valueChange, value: viewModel.totalAmount)
            }
            ChartView(
                viewModel: viewModel,
                animateEntrance: animateEntrance,
                onOpenAdvancedChart: onOpenAdvancedChart
            )
        }
        .padding(DS.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
