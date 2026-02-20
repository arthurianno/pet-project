import SwiftUI

struct HomeHeaderCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var showCalculationInfo = false

    let viewModel: HomeHeaderCardViewModel
    let animateEntrance: Bool
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                    Text("Remaining this month")
                        .font(.headline)
                        .foregroundStyle(.secondary)

                    if viewModel.hasNegativeRemaining {
                        HStack(spacing: 0) {
                            Text("-")
                            AnimatedCurrencyText(value: viewModel.monthRemainingAmount, code: viewModel.currencyCode)
                        }
                        .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                        .foregroundStyle(viewModel.monthRemainingColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.58)
                        .allowsTightening(true)
                        .monospacedDigit()
                        .animation(DS.Motion.valueStrongChange, value: viewModel.monthRemainingAmount)
                    } else {
                        AnimatedCurrencyText(value: viewModel.monthRemainingAmount, code: viewModel.currencyCode)
                            .font(.system(size: DS.Typography.dailyAmount, weight: .bold, design: .rounded))
                            .foregroundStyle(viewModel.monthRemainingColor)
                            .lineLimit(1)
                            .minimumScaleFactor(0.58)
                            .allowsTightening(true)
                            .monospacedDigit()
                            .animation(DS.Motion.valueStrongChange, value: viewModel.monthRemainingAmount)
                    }
                }
                .layoutPriority(1)

                Spacer()

                VStack(alignment: .trailing, spacing: DS.Spacing.xs) {
                    Text(viewModel.monthStatusTitle)
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, DS.Spacing.md)
                        .padding(.vertical, DS.Spacing.xs)
                        .background(viewModel.monthStatusBackgroundColor, in: Capsule())
                        .foregroundStyle(viewModel.monthStatusForegroundColor)

                    if let crisisBadgeTitle = viewModel.crisisBadgeTitle {
                        Text(crisisBadgeTitle)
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
                    Text(viewModel.usagePercentText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(viewModel.usagePercentColor)
                    Spacer()
                }

                ProgressView(value: viewModel.usageProgress)
                    .tint(viewModel.usageProgressColor)
                    .scaleEffect(x: 1, y: 1.4, anchor: .center)
                    .animation(DS.Motion.progressChange, value: viewModel.usageProgress)
            }

            HomeWeeklyMiniChart(
                viewModel: viewModel.weeklyMiniChart,
                animateEntrance: animateEntrance,
                onOpenAdvancedChart: onOpenAdvancedChart
            )

            Text(viewModel.footerText)
                .font(.subheadline)
                .foregroundStyle(viewModel.footerColor)
        }
        .frame(maxWidth: .infinity)
        .padding(18)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
        .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
        .alert(viewModel.calculationAlertTitle, isPresented: $showCalculationInfo) {
            Button(viewModel.calculationAlertButtonTitle, role: .cancel) {}
        } message: {
            Text(viewModel.calculationAlertMessage)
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

                AnimatedCurrencyText(value: viewModel.dailyLimitAmount, code: viewModel.currencyCode)
                    .font(.subheadline.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.primary)
            }

            Text(viewModel.dailyBalanceText)
                .font(.caption)
                .foregroundStyle(viewModel.dailyBalanceColor)
        }
        .padding(DS.Spacing.md)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
