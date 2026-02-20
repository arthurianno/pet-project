import Foundation
import SwiftUI

struct HomeHeaderCardViewModel {
    let currencyCode: String
    let monthRemainingAmount: Double
    let hasNegativeRemaining: Bool
    let monthRemainingColor: Color

    let monthStatusTitle: String
    let monthStatusForegroundColor: Color
    let monthStatusBackgroundColor: Color
    let crisisBadgeTitle: String?

    let usagePercentText: String
    let usagePercentColor: Color
    let usageProgress: Double
    let usageProgressColor: Color

    let footerText: String
    let footerColor: Color

    let dailyLimitAmount: Double
    let dailyBalanceText: String
    let dailyBalanceColor: Color

    let weeklyMiniChart: HomeWeeklyMiniChartViewModel

    let calculationAlertTitle: LocalizedStringKey = "How it is calculated"
    let calculationAlertButtonTitle: LocalizedStringKey = "OK"
    let calculationAlertMessage: String = String(
        localized: "Remaining this month = monthly budget - total expenses this month.\nDaily limit today = remaining this month / days left.\nIf anti-crisis mode is active, daily limit may be replaced by the selected scenario."
    )

    init(
        summary: BudgetSummary,
        displayedTodayLimit: Double,
        displayedDailyBalance: Double,
        isOverDailyNow: Bool,
        crisisModeTitle: String?,
        usagePercent: Int,
        cappedUsage: Double,
        weekPoints: [HomeDailySpendPoint],
        currencyCode: String
    ) {
        self.currencyCode = currencyCode
        self.monthRemainingAmount = abs(summary.rawMonthRemaining)
        self.hasNegativeRemaining = summary.rawMonthRemaining < 0
        self.monthRemainingColor = hasNegativeRemaining ? .red : .primary

        self.monthStatusTitle = summary.isOverMonth ? String(localized: "Overspent") : String(localized: "On track")
        self.monthStatusForegroundColor = summary.isOverMonth ? .red : .green
        self.monthStatusBackgroundColor = summary.isOverMonth
            ? Color.red.opacity(0.18)
            : Color.green.opacity(0.18)

        if let crisisModeTitle {
            self.crisisBadgeTitle = String.localizedStringWithFormat(
                String(localized: "Anti-crisis: %@"),
                crisisModeTitle
            )
        } else {
            self.crisisBadgeTitle = nil
        }

        self.usagePercentText = "\(usagePercent)%"
        self.usagePercentColor = summary.isOverMonth ? .red : .secondary
        self.usageProgress = cappedUsage
        self.usageProgressColor = summary.isOverMonth ? .red : .green

        if summary.isOverMonth {
            self.footerText = String.localizedStringWithFormat(
                String(localized: "Over monthly budget by %@"),
                CurrencyFormatterService.string(from: abs(summary.rawMonthRemaining), code: currencyCode)
            )
            self.footerColor = .red
        } else {
            self.footerText = String.localizedStringWithFormat(
                String(localized: "Days left: %lld"),
                summary.daysRemaining
            )
            self.footerColor = .secondary
        }

        self.dailyLimitAmount = displayedTodayLimit
        self.dailyBalanceText = isOverDailyNow
            ? String.localizedStringWithFormat(
                String(localized: "Exceeded today by %@"),
                CurrencyFormatterService.string(from: abs(displayedDailyBalance), code: currencyCode)
            )
            : String.localizedStringWithFormat(
                String(localized: "Left today: %@"),
                CurrencyFormatterService.string(from: displayedDailyBalance, code: currencyCode)
            )
        self.dailyBalanceColor = isOverDailyNow ? .red : .secondary

        self.weeklyMiniChart = HomeWeeklyMiniChartViewModel(points: weekPoints, currencyCode: currencyCode)
    }
}
