import SwiftUI

struct HomeStatsRow: View {
    let summary: BudgetSummary
    let monthlyBudget: Double
    let currencyCode: String

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            HomeStatCard(
                title: "Spent",
                amount: summary.monthSpent,
                currencyCode: currencyCode,
                systemImage: "arrow.up.circle.fill",
                tint: .red
            )

            HomeStatCard(
                title: "Budget",
                amount: monthlyBudget,
                currencyCode: currencyCode,
                systemImage: "target",
                tint: .blue
            )

            HomeStatCard(
                title: "Remaining",
                amount: max(summary.rawMonthRemaining, 0),
                currencyCode: currencyCode,
                systemImage: "leaf.fill",
                tint: .green
            )
        }
    }
}

private struct HomeStatCard: View {
    let title: LocalizedStringKey
    let amount: Double
    let currencyCode: String
    let systemImage: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label(title, systemImage: systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(tint)

            AnimatedCurrencyText(value: amount, code: currencyCode)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .animation(DS.Motion.valueChange, value: amount)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Spacing.lg)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
