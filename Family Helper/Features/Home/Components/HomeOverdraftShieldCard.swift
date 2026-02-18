import SwiftUI

struct HomeOverdraftShieldCard: View {
    let snapshot: OverdraftShieldSnapshot
    let currencyCode: String
    let onOpenAdvancedChart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            header
            alertText
            forecastStrip
            metricsRow

            if !snapshot.cuts.isEmpty {
                cutsSection
            }

            Button(action: onOpenAdvancedChart) {
                Label("Open detailed chart", systemImage: "chart.xyaxis.line")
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
            Label("Overdraft shield", systemImage: "shield.lefthalf.filled")
                .font(.headline)

            Spacer()

            Text(riskTitle)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, DS.Spacing.sm)
                .padding(.vertical, DS.Spacing.xs)
                .background(riskColor.opacity(0.16), in: Capsule())
                .foregroundStyle(riskColor)
        }
    }

    private var alertText: some View {
        Group {
            if let date = snapshot.projectedOverdraftDate {
                Text(
                    String.localizedStringWithFormat(
                        String(localized: "Projected overdraft on %@."),
                        dayText(date)
                    )
                )
            } else {
                Text(
                    String.localizedStringWithFormat(
                        String(localized: "No overdraft risk in next %lld days."),
                        snapshot.horizonDays
                    )
                )
            }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }

    private var forecastStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: DS.Spacing.sm) {
                ForEach(snapshot.forecast, id: \.date) { point in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(point.date.formatted(.dateTime.weekday(.abbreviated)))
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Text(amountText(point.projectedBalance))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(point.projectedBalance >= 0 ? Color.green : Color.red)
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
            shieldMetric(
                title: String(localized: "Expected spend/day"),
                value: amountText(abs(snapshot.projectedDailySpend))
            )
            shieldMetric(
                title: String(localized: "Need cut/day"),
                value: amountText(abs(snapshot.requiredDailyCut))
            )
        }
    }

    private var cutsSection: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Text("Auto-cut plan")
                .font(.subheadline.weight(.semibold))

            ForEach(snapshot.cuts.prefix(3), id: \.category) { cut in
                HStack(spacing: DS.Spacing.sm) {
                    Image(systemName: HomeCategoryStyle.icon(for: cut.category))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(HomeCategoryStyle.color(for: cut.category))
                        .frame(width: 22, height: 22)
                        .background(HomeCategoryStyle.color(for: cut.category).opacity(0.16), in: Circle())

                    Text(HomeCategoryStyle.titleKey(for: cut.category))
                        .font(.caption.weight(.medium))

                    Spacer()

                    Text(
                        String.localizedStringWithFormat(
                            String(localized: "-%@ / day"),
                            amountText(cut.dailyCut)
                        )
                    )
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

    private var riskTitle: String {
        switch snapshot.riskLevel {
        case .safe:
            return String(localized: "Safe")
        case .warning:
            return String(localized: "Warning")
        case .critical:
            return String(localized: "Critical")
        }
    }

    private var riskColor: Color {
        switch snapshot.riskLevel {
        case .safe:
            return .green
        case .warning:
            return .orange
        case .critical:
            return .red
        }
    }

    private func amountText(_ value: Double) -> String {
        CurrencyFormatterService.string(from: value, code: currencyCode)
    }

    private func dayText(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month())
    }
}
