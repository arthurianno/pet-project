import SwiftUI

struct HomeWeeklyMiniChart: View {
    @Environment(\.colorScheme) private var colorScheme

    let points: [HomeDailySpendPoint]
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

            HStack(alignment: .bottom, spacing: DS.Spacing.xs) {
                ForEach(Array(points.enumerated()), id: \.element.id) { index, point in
                    VStack(spacing: 5) {
                        RoundedRectangle(cornerRadius: DS.Radius.xxs, style: .continuous)
                            .fill(
                                point.amount > 0
                                ? Color.accentColor.opacity(colorScheme == .dark ? 0.9 : 0.78)
                                : Color.secondary.opacity(colorScheme == .dark ? 0.24 : 0.14)
                            )
                            .frame(
                                height: max(
                                    DS.Size.miniChartBarMinHeight,
                                    (point.amount / maxAmount) * DS.Size.miniChartBarMaxHeight
                                )
                            )
                            .scaleEffect(y: animateEntrance ? 1 : 0.05, anchor: .bottom)
                            .animation(
                                DS.Motion.emphasis.delay(0.24 + Double(index) * 0.04),
                                value: animateEntrance
                            )

                        Text(point.date.formatted(.dateTime.weekday(.narrow)))
                            .font(.system(size: DS.Typography.miniChartWeekday, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .bottom)
                }
            }
            .frame(height: DS.Size.miniChartHeight, alignment: .bottom)
        }
        .padding(DS.Spacing.md)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
