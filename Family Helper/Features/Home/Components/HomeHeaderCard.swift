import SwiftUI

struct HomeHeaderCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let summary: BudgetSummary
    let usagePercent: Int
    let cappedUsage: Double
    let weekPoints: [HomeDailySpendPoint]
    let monthlyBudget: Double
    let currencyCode: String
    let animateEntrance: Bool

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    if summary.isOverDaily {
                        Text("Daily target exceeded")
                            .font(.headline)
                            .foregroundStyle(.red)
                    } else {
                        Text("Today you can spend")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }

                    if summary.isOverDaily {
                        HStack(spacing: 0) {
                            Text("-")
                            AnimatedCurrencyText(value: abs(summary.dailyBalance), code: currencyCode)
                        }
                        .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                        .foregroundStyle(.red)
                        .monospacedDigit()
                        .animation(DS.Motion.valueStrongChange, value: summary.dailyBalance)
                    } else {
                        AnimatedCurrencyText(value: summary.todayLimit, code: currencyCode)
                            .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                            .monospacedDigit()
                            .animation(DS.Motion.valueStrongChange, value: summary.todayLimit)
                    }
                }

                Spacer()

                Text(summary.isOverMonth ? "Overspent" : "On track")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(
                        summary.isOverMonth
                        ? Color.red.opacity(0.18)
                        : Color.green.opacity(0.18),
                        in: Capsule()
                    )
                    .foregroundStyle(summary.isOverMonth ? .red : .green)
            }

            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                HStack {
                    Text("This month used")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(usagePercent)%")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(summary.isOverMonth ? .red : .secondary)
                    Spacer()
                }

                ProgressView(value: cappedUsage)
                    .tint(summary.isOverMonth ? .red : .green)
                    .scaleEffect(x: 1, y: 1.4, anchor: .center)
                    .animation(DS.Motion.progressChange, value: cappedUsage)
            }

            HomeWeeklyMiniChart(
                points: weekPoints,
                monthExpenses: summary.monthExpenses,
                monthStart: summary.monthStart,
                monthEnd: summary.monthEnd,
                monthBudget: monthlyBudget,
                currencyCode: currencyCode,
                animateEntrance: animateEntrance
            )

            if summary.isOverMonth {
                Text("Over monthly budget by \(CurrencyFormatterService.string(from: abs(summary.rawMonthRemaining), code: currencyCode))")
                    .font(.subheadline)
                    .foregroundStyle(.red)
            } else {
                Text("Remaining this month: \(CurrencyFormatterService.string(from: summary.rawMonthRemaining, code: currencyCode))\nDays left: \(summary.daysRemaining)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
        .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
    }
}
