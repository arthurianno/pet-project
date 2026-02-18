//
//  AdvancedChartView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 13.02.26.
//

import Charts
import SwiftUI

struct AdvancedChartView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    @StateObject private var viewModel: AdvancedChartViewModel

    init(
        monthExpenses: [Expense],
        monthStart: Date,
        monthEnd: Date,
        monthBudget: Double,
        currencyCode: String
    ) {
        _viewModel = StateObject(
            wrappedValue: AdvancedChartViewModel(
                monthExpenses: monthExpenses,
                monthStart: monthStart,
                monthEnd: monthEnd,
                monthBudget: monthBudget,
                currencyCode: currencyCode
            )
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.xl) {
                    heroCard
                    controlsCard
                    chartCard
                    insightsCard
                    topExpensesCard
                }
                .padding(.horizontal, DS.Spacing.section)
                .padding(.vertical, DS.Spacing.section)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("Advanced chart")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.lg) {
            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text(viewModel.periodTitle)
                    .font(.headline)
                Text(viewModel.periodRangeLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: DS.Spacing.md) {
                MetricPill(
                    title: "Spent",
                    value: viewModel.amountText(viewModel.snapshot.metrics.spent),
                    tint: .primary
                )
                MetricPill(
                    title: "Avg/day",
                    value: viewModel.amountText(viewModel.snapshot.metrics.averageDaily),
                    tint: .secondary
                )
                MetricPill(
                    title: "Month left",
                    value: viewModel.amountText(abs(viewModel.snapshot.metrics.remainingMonth)),
                    tint: viewModel.snapshot.metrics.remainingMonth >= 0 ? .green : .red,
                    prefix: viewModel.snapshot.metrics.remainingMonth >= 0 ? nil : "-"
                )
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .stroke(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
    }

    private var controlsCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Picker("Period", selection: $viewModel.period) {
                ForEach(AdvancedChartPeriod.presetCases) { period in
                    Text(period.controlTitle).tag(period)
                }
            }
            .pickerStyle(.segmented)

            customRangeControl

            Picker("Mode", selection: $viewModel.mode) {
                ForEach(AdvancedChartMode.allCases) { mode in
                    Text(mode.title).tag(mode)
                }
            }
            .pickerStyle(.segmented)
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var customRangeControl: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            HStack(spacing: DS.Spacing.xs) {
                Image(systemName: "calendar")
                    .font(.caption.weight(.semibold))
                Text("Period")
                    .font(.caption.weight(.semibold))
                Spacer()
                if viewModel.isCustomRangeActive {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.accentColor)
                }
            }
            .foregroundStyle(.secondary)

            Text(viewModel.customRangeLabel)
                .font(.caption2)
                .foregroundStyle(.secondary)

            HStack(spacing: DS.Spacing.sm) {
                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: "arrow.left.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    DatePicker(
                        "",
                        selection: $viewModel.customStartDate,
                        in: viewModel.customStartSelectionRange,
                        displayedComponents: .date
                    )
                    .labelsHidden()
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HStack(spacing: DS.Spacing.xs) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    DatePicker(
                        "",
                        selection: $viewModel.customEndDate,
                        in: viewModel.customEndSelectionRange,
                        displayedComponents: .date
                    )
                    .labelsHidden()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button(action: viewModel.applyCustomRange) {
                Label("Apply", systemImage: "checkmark.circle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(12)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                .stroke(.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Details")
                .font(.headline)

            if viewModel.snapshot.state == .empty {
                ContentUnavailableView(
                    "No expenses in selected period",
                    systemImage: "chart.bar.xaxis",
                    description: Text("Add expenses or change period filter.")
                )
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Spacing.section)
            } else {
                switch viewModel.mode {
                case .spending:
                    spendingChart
                case .byCategory:
                    categoriesBreakdown
                case .trend:
                    trendChart
                }
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var spendingChart: some View {
        Chart(viewModel.snapshot.points) { point in
            AreaMark(
                x: .value("Date", point.date),
                y: .value("Amount", point.amount)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.accentColor.opacity(0.34), Color.accentColor.opacity(0.04)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            LineMark(
                x: .value("Date", point.date),
                y: .value("Amount", point.amount)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(Color.accentColor)
            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .frame(height: 220)
    }

    private var trendChart: some View {
        Chart(viewModel.snapshot.points) { point in
            BarMark(
                x: .value("Date", point.date, unit: .day),
                y: .value("Amount", point.amount)
            )
            .foregroundStyle(Color.accentColor.gradient)
            .cornerRadius(4)
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .frame(height: 220)
    }

    private var categoriesBreakdown: some View {
        VStack(spacing: DS.Spacing.md) {
            ForEach(viewModel.snapshot.categories.prefix(6)) { category in
                VStack(spacing: DS.Spacing.xs) {
                    HStack(spacing: DS.Spacing.sm) {
                        Image(systemName: HomeCategoryStyle.icon(for: category.category))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(HomeCategoryStyle.color(for: category.category))
                            .frame(width: 24, height: 24)
                            .background(HomeCategoryStyle.color(for: category.category).opacity(0.16), in: Circle())

                        Text(HomeCategoryStyle.titleKey(for: category.category))
                            .font(.subheadline.weight(.medium))

                        Spacer()

                        Text(viewModel.amountText(category.total))
                            .font(.subheadline.weight(.semibold))

                        Text("\(Int((category.share * 100).rounded()))%")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    ProgressView(value: category.share)
                        .tint(HomeCategoryStyle.color(for: category.category))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var insightsCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Insights")
                .font(.headline)

            InsightRow(
                title: "Peak day",
                value: peakDayText
            )

            InsightRow(
                title: "Top category",
                value: topCategoryText
            )

            InsightRow(
                title: "Forecast month spend",
                value: viewModel.amountText(viewModel.snapshot.insights.projectedMonthSpend)
            )

            InsightRow(
                title: "Risk level",
                value: viewModel.riskTitle,
                valueColor: riskColor
            )
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var topExpensesCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Top expenses")
                .font(.headline)

            if viewModel.snapshot.topExpenses.isEmpty {
                Text("No expenses for selected period.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(viewModel.snapshot.topExpenses) { expense in
                    HStack(spacing: DS.Spacing.sm) {
                        Image(systemName: HomeCategoryStyle.icon(for: expense.category))
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(HomeCategoryStyle.color(for: expense.category))
                            .frame(width: 28, height: 28)
                            .background(
                                HomeCategoryStyle.color(for: expense.category).opacity(0.16),
                                in: Circle()
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(HomeCategoryStyle.titleKey(for: expense.category))
                                .font(.subheadline.weight(.medium))
                            Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Text(viewModel.amountText(expense.amount))
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private var peakDayText: String {
        guard let peak = viewModel.snapshot.insights.peakDay else {
            return String(localized: "No data")
        }

        let dateText = peak.date.formatted(date: .abbreviated, time: .omitted)
        return "\(dateText) · \(viewModel.amountText(peak.amount))"
    }

    private var topCategoryText: String {
        guard let top = viewModel.snapshot.insights.topCategory else {
            return String(localized: "No data")
        }
        let key = ExpenseCategory.from(rawValue: top.category).rawValue
        let localizedCategory = String(localized: String.LocalizationValue(key))
        return "\(localizedCategory) · \(viewModel.amountText(top.total))"
    }

    private var riskColor: Color {
        switch viewModel.snapshot.insights.risk {
        case .safe:
            return .green
        case .warning:
            return .orange
        case .overspend:
            return .red
        }
    }
}

private struct MetricPill: View {
    let title: LocalizedStringKey
    let value: String
    let tint: Color
    var prefix: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text((prefix ?? "") + value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, DS.Spacing.xs)
        .padding(.horizontal, DS.Spacing.sm)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.sm, style: .continuous))
    }
}

private struct InsightRow: View {
    let title: LocalizedStringKey
    let value: String
    var valueColor: Color = .primary

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(valueColor)
                .multilineTextAlignment(.trailing)
        }
    }
}

#Preview {
    let now = Date()
    let calendar = Calendar.current
    let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now)) ?? now
    let end = calendar.date(byAdding: .month, value: 1, to: start) ?? now

    let demoExpenses = [
        Expense(amount: 250, date: calendar.date(byAdding: .day, value: -1, to: now) ?? now, category: "Groceries"),
        Expense(amount: 990, date: calendar.date(byAdding: .day, value: -2, to: now) ?? now, category: "Transport"),
        Expense(amount: 430, date: calendar.date(byAdding: .day, value: -3, to: now) ?? now, category: "Dining"),
        Expense(amount: 160, date: calendar.date(byAdding: .day, value: -4, to: now) ?? now, category: "Groceries"),
        Expense(amount: 720, date: calendar.date(byAdding: .day, value: -5, to: now) ?? now, category: "Home")
    ]

    AdvancedChartView(
        monthExpenses: demoExpenses,
        monthStart: start,
        monthEnd: end,
        monthBudget: 3000,
        currencyCode: "RUB"
    )
}
