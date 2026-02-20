import SwiftUI

struct HomeOverdraftShieldCard: View {
    let viewModel: HomeOverdraftShieldCardViewModel
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            header
            alertText
            forecastStrip
            metricsRow

            if !viewModel.cuts.isEmpty {
                cutsSection
            }

            Button(action: onOpenAdvancedChart) {
                Label(viewModel.openDetailsTitle, systemImage: "chart.xyaxis.line")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var header: some View {
        HStack(spacing: DS.Spacing.sm) {
            Label(viewModel.title, systemImage: "shield.lefthalf.filled")
                .font(.headline)

            Spacer()

            Text(viewModel.riskTitle)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, DS.Spacing.sm)
                .padding(.vertical, DS.Spacing.xs)
                .background(viewModel.riskColor.opacity(0.16), in: Capsule())
                .foregroundStyle(viewModel.riskColor)
        }
    }

    private var alertText: some View {
        Text(viewModel.alertText)
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    private var forecastStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Spacing.sm) {
                ForEach(viewModel.forecastItems) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.weekdayText)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text(item.balanceText)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(item.balanceColor)
                    }
                    .padding(.horizontal, DS.Spacing.sm)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous))
                }
            }
            .padding(.vertical, 1)
        }
    }

    private var metricsRow: some View {
        HStack(spacing: DS.Spacing.md) {
            ForEach(viewModel.metrics) { metric in
                shieldMetric(title: metric.title, value: metric.value)
            }
        }
    }

    private var cutsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text(viewModel.autoCutTitle)
                .font(.subheadline.weight(.semibold))

            ForEach(viewModel.cuts) { cut in
                HStack(spacing: DS.Spacing.sm) {
                    Image(systemName: cut.icon)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(cut.iconColor)
                        .frame(width: 22, height: 22)
                        .background(cut.iconColor.opacity(0.16), in: Circle())

                    Text(cut.categoryTitleKey)
                        .font(.caption.weight(.medium))

                    Spacer()

                    Text(cut.amountText)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.primary)
                }
            }
        }
    }

    private func shieldMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DS.Spacing.sm)
        .padding(.vertical, DS.Spacing.xs)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous))
    }
}
