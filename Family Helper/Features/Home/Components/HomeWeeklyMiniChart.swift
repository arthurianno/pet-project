import SwiftUI

struct HomeWeeklyMiniChart: View {
    let points: [HomeDailySpendPoint]
    let monthExpenses: [Expense]
    let monthStart: Date
    let monthEnd: Date
    let monthBudget: Double
    let currencyCode: String
    let animateEntrance: Bool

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
                monthExpenses: monthExpenses,
                monthStart: monthStart,
                monthEnd: monthEnd,
                monthBudget: monthBudget,
                currencyCode: currencyCode,
                animateEntrance: animateEntrance
            )
        }
        .padding(DS.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
