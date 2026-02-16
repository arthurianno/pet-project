import Foundation

enum HomeCrisisMode: String, Codable, CaseIterable, Identifiable {
    case soft
    case strict
    case combo

    var id: String { rawValue }

    var title: String {
        switch self {
        case .soft:
            return String(localized: "Soft")
        case .strict:
            return String(localized: "Strict")
        case .combo:
            return String(localized: "Combo")
        }
    }

    var subtitle: String {
        switch self {
        case .soft:
            return String(localized: "Spread overspend across the remaining month.")
        case .strict:
            return String(localized: "Recover overspend over the next 7 days.")
        case .combo:
            return String(localized: "Recover overspend and create a safety reserve.")
        }
    }
}

struct HomeCrisisScenario: Identifiable {
    let mode: HomeCrisisMode
    let dailyLimit: Double
    let followupDailyLimit: Double?
    let strictWindowDays: Int?
    let reserveAmount: Double

    var id: String { mode.rawValue }
}

struct HomeCrisisPlan: Codable {
    let mode: HomeCrisisMode
    let monthStart: Date
    let activatedAt: Date
    let dailyLimit: Double
    let followupDailyLimit: Double?
    let strictWindowDays: Int?
    let reserveAmount: Double

    func effectiveDailyLimit(now: Date = Date(), calendar: Calendar = .current) -> Double {
        guard mode == .strict,
              let strictWindowDays,
              let followupDailyLimit else {
            return dailyLimit
        }

        let startDay = calendar.startOfDay(for: activatedAt)
        let currentDay = calendar.startOfDay(for: now)
        let daysSinceActivation = calendar.dateComponents([.day], from: startDay, to: currentDay).day ?? 0

        if daysSinceActivation >= strictWindowDays {
            return followupDailyLimit
        }

        return dailyLimit
    }

    func matches(monthStart: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(self.monthStart, equalTo: monthStart, toGranularity: .month)
    }
}

enum HomeCrisisPlanner {
    static func buildScenarios(
        summary: BudgetSummary,
        monthlyBudget: Double,
        currentDailyLimit: Double? = nil,
        reservePercent: Double = 0.05
    ) -> [HomeCrisisScenario] {
        let baselineDailyLimit = max(0, currentDailyLimit ?? summary.todayLimit)
        let overspendToday = max(0, summary.todaySpent - baselineDailyLimit)
        guard overspendToday > 0 else { return [] }

        let daysLeft = max(1, summary.daysRemaining - 1)
        let monthRemaining = max(0, summary.rawMonthRemaining)
        let baseDaily = monthRemaining / Double(daysLeft)

        let softDaily = max(0, baseDaily - overspendToday / Double(daysLeft))
        let soft = HomeCrisisScenario(
            mode: .soft,
            dailyLimit: softDaily,
            followupDailyLimit: nil,
            strictWindowDays: nil,
            reserveAmount: 0
        )

        let strictWindow = min(7, daysLeft)
        let strictDaily = max(0, baseDaily - overspendToday / Double(strictWindow))
        let remainingAfterWindow = max(0, monthRemaining - strictDaily * Double(strictWindow))
        let strictTailDays = max(1, daysLeft - strictWindow)
        let strictTailLimit = remainingAfterWindow / Double(strictTailDays)
        let strict = HomeCrisisScenario(
            mode: .strict,
            dailyLimit: strictDaily,
            followupDailyLimit: strictTailLimit,
            strictWindowDays: strictWindow,
            reserveAmount: 0
        )

        let reserveAmount = max(0, monthlyBudget * reservePercent)
        let comboDaily = max(0, baseDaily - (overspendToday + reserveAmount) / Double(daysLeft))
        let combo = HomeCrisisScenario(
            mode: .combo,
            dailyLimit: comboDaily,
            followupDailyLimit: nil,
            strictWindowDays: nil,
            reserveAmount: reserveAmount
        )

        return [soft, strict, combo]
    }

    static func plan(
        from scenario: HomeCrisisScenario,
        monthStart: Date,
        activatedAt: Date = Date()
    ) -> HomeCrisisPlan {
        HomeCrisisPlan(
            mode: scenario.mode,
            monthStart: monthStart,
            activatedAt: activatedAt,
            dailyLimit: scenario.dailyLimit,
            followupDailyLimit: scenario.followupDailyLimit,
            strictWindowDays: scenario.strictWindowDays,
            reserveAmount: scenario.reserveAmount
        )
    }
}
