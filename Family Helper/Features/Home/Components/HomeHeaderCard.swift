import SwiftUI

struct HomeHeaderCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var showCalculationInfo = false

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
                    Text("Remaining this month")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    if summary.rawMonthRemaining < 0 {
                        HStack(spacing: 0) {
                            Text("-")
                            AnimatedCurrencyText(value: abs(summary.rawMonthRemaining), code: currencyCode)
                        }
                        .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                        .foregroundStyle(.red)
                        .lineLimit(1)
                        .minimumScaleFactor(0.58)
                        .allowsTightening(true)
                        .monospacedDigit()
                        .animation(DS.Motion.valueStrongChange, value: summary.rawMonthRemaining)
                    } else {
                        AnimatedCurrencyText(value: summary.rawMonthRemaining, code: currencyCode)
                            .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.58)
                            .allowsTightening(true)
                            .monospacedDigit()
                            .animation(DS.Motion.valueStrongChange, value: summary.rawMonthRemaining)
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

            dailyLimitRow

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
                Text("Days left: \(summary.daysRemaining)")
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
        .alert("How it is calculated", isPresented: $showCalculationInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(
                String(
                    localized: "Remaining this month = monthly budget - total expenses this month.\nDaily limit today = remaining this month / days left.\nIf anti-crisis mode is active, daily limit may be replaced by the selected scenario."
                )
            )
        }
    }

    private var dailyLimitRow: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            HStack(spacing: DS.Spacing.xs) {
                Text("Daily limit today")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)

                Button {
                    showCalculationInfo = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

                Spacer()

                AnimatedCurrencyText(value: displayedTodayLimit, code: currencyCode)
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
            }

            if isOverDailyNow {
                Text(
                    String.localizedStringWithFormat(
                        String(localized: "Exceeded today by %@"),
                        CurrencyFormatterService.string(from: abs(displayedDailyBalance), code: currencyCode)
                    )
                )
                .font(.caption)
                .foregroundStyle(.red)
            } else {
                Text(
                    String.localizedStringWithFormat(
                        String(localized: "Left today: %@"),
                        CurrencyFormatterService.string(from: displayedDailyBalance, code: currencyCode)
                    )
                )
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(DS.Spacing.md)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
