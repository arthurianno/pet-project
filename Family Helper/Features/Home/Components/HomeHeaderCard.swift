import SwiftUI

struct HomeHeaderCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let summary: BudgetSummary
    let displayedTodayLimit: Double
    let displayedDailyBalance: Double
    let isOverDailyNow: Bool
    let crisisModeTitle: String?
    let usagePercent: Int
    let cappedUsage: Double
    let weekPoints: [HomeDailySpendPoint]
    let monthlyBudget: Double
    let currencyCode: String
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    if isOverDailyNow {
                        Text("Daily target exceeded")
                            .font(.headline)
                            .foregroundStyle(.red)
                    } else {
                        Text("Today you can spend")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }

                    if isOverDailyNow {
                        HStack(spacing: 0) {
                            Text("-")
                            AnimatedCurrencyText(value: abs(displayedDailyBalance), code: currencyCode)
                        }
                        .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                        .foregroundStyle(.red)
                        .lineLimit(1)
                        .minimumScaleFactor(0.58)
                        .allowsTightening(true)
                        .monospacedDigit()
                        .animation(DS.Motion.valueStrongChange, value: displayedDailyBalance)
                    } else {
                        AnimatedCurrencyText(value: displayedTodayLimit, code: currencyCode)
                            .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.58)
                            .allowsTightening(true)
                            .monospacedDigit()
                            .animation(DS.Motion.valueStrongChange, value: displayedTodayLimit)
                    }
                }
                .layoutPriority(1)

                Spacer()

                VStack(alignment: .trailing, spacing: DS.Spacing.xs) {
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

                    if let crisisModeTitle {
                        Text("Anti-crisis: \(crisisModeTitle)")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, DS.Spacing.sm)
                            .padding(.vertical, DS.Spacing.xs)
                            .background(Color.accentColor.opacity(0.14), in: Capsule())
                            .foregroundStyle(Color.accentColor)
                    }
                }
                .fixedSize(horizontal: true, vertical: false)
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
                currencyCode: currencyCode,
                animateEntrance: animateEntrance,
                onOpenAdvancedChart: onOpenAdvancedChart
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
