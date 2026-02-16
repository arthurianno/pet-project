import SwiftUI

struct HomeWeeklyMiniChart: View {
    let points: [HomeDailySpendPoint]
    let currencyCode: String
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        let maxAmount = max(points.map(\.amount).max() ?? 0, 1)
        let sevenDayTotal = points.reduce(0) { $0 + $1.amount }

        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Text("Last 7 days")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                AnimatedCurrencyText(value: sevenDayTotal, code: currencyCode)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                    .animation(DS.Motion.valueChange, value: sevenDayTotal)
            }
            ChartView(
                points: points,
                maxAmount: maxAmount,
                animateEntrance: animateEntrance,
                onOpenAdvancedChart: onOpenAdvancedChart
            )
        }
        .padding(DS.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
