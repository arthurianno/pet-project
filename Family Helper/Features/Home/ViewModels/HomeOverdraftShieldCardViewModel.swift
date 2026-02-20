import Foundation
import SwiftUI

struct HomeOverdraftShieldCardViewModel {
    struct ForecastItem: Identifiable {
        let id: Date
        let weekdayText: String
        let balanceText: String
        let balanceColor: Color
    }

    struct Metric: Identifiable {
        let id: String
        let title: String
        let value: String
    }

    struct Cut: Identifiable {
        let id: String
        let icon: String
        let iconColor: Color
        let categoryTitleKey: LocalizedStringKey
        let amountText: String
    }

    let title: LocalizedStringKey = "Overdraft shield"
    let openDetailsTitle: LocalizedStringKey = "Open detailed chart"
    let autoCutTitle: LocalizedStringKey = "Auto-cut plan"

    let riskTitle: String
    let riskColor: Color
    let alertText: String
    let forecastItems: [ForecastItem]
    let metrics: [Metric]
    let cuts: [Cut]

    init(snapshot: OverdraftShieldSnapshot, currencyCode: String) {
        self.riskTitle = Self.makeRiskTitle(snapshot.riskLevel)
        self.riskColor = Self.makeRiskColor(snapshot.riskLevel)
        self.alertText = Self.makeAlertText(snapshot, currencyCode: currencyCode)

        self.forecastItems = snapshot.forecast.map { point in
            ForecastItem(
                id: point.date,
                weekdayText: point.date.formatted(.dateTime.weekday(.abbreviated)),
                balanceText: CurrencyFormatterService.string(from: point.projectedBalance, code: currencyCode),
                balanceColor: point.projectedBalance >= 0 ? .green : .red
            )
        }

        self.metrics = [
            Metric(
                id: "expected",
                title: String(localized: "Expected spend/day"),
                value: CurrencyFormatterService.string(from: abs(snapshot.projectedDailySpend), code: currencyCode)
            ),
            Metric(
                id: "cut",
                title: String(localized: "Need cut/day"),
                value: CurrencyFormatterService.string(from: abs(snapshot.requiredDailyCut), code: currencyCode)
            )
        ]

        self.cuts = snapshot.cuts.prefix(3).map { cut in
            Cut(
                id: cut.category,
                icon: HomeCategoryStyle.icon(for: cut.category),
                iconColor: HomeCategoryStyle.color(for: cut.category),
                categoryTitleKey: HomeCategoryStyle.titleKey(for: cut.category),
                amountText: String.localizedStringWithFormat(
                    String(localized: "-%@ / day"),
                    CurrencyFormatterService.string(from: cut.dailyCut, code: currencyCode)
                )
            )
        }
    }

    private static func makeAlertText(_ snapshot: OverdraftShieldSnapshot, currencyCode: String) -> String {
        if let date = snapshot.projectedOverdraftDate {
            return String.localizedStringWithFormat(
                String(localized: "Projected overdraft on %@."),
                date.formatted(.dateTime.weekday(.wide).day().month())
            )
        }

        return String.localizedStringWithFormat(
            String(localized: "No overdraft risk in next %lld days."),
            snapshot.horizonDays
        )
    }

    private static func makeRiskTitle(_ level: OverdraftShieldRiskLevel) -> String {
        switch level {
        case .safe:
            return String(localized: "Safe")
        case .warning:
            return String(localized: "Warning")
        case .critical:
            return String(localized: "Critical")
        }
    }

    private static func makeRiskColor(_ level: OverdraftShieldRiskLevel) -> Color {
        switch level {
        case .safe:
            return .green
        case .warning:
            return .orange
        case .critical:
            return .red
        }
    }
}
