import Foundation

enum HomePresentationBuilder {
    static func buildState(
        settings: BudgetSettings,
        expenses: [Expense],
        crisisPlanData: Data
    ) -> HomeViewState {
        let summary = BudgetSummary.make(settings: settings, expenses: expenses)
        let monthlyBudget = max(0, settings.monthlyBudget)
        let activePlan = activeCrisisPlan(from: crisisPlanData, monthStart: summary.monthStart)

        let effectiveTodayLimit = activePlan?.effectiveDailyLimit() ?? summary.todayLimit
        let effectiveDailyBalance = effectiveTodayLimit - summary.todaySpent
        let isOverDailyNow = effectiveDailyBalance < 0

        let crisisScenarios = HomeCrisisPlanner.buildScenarios(
            summary: summary,
            monthlyBudget: monthlyBudget,
            currentDailyLimit: effectiveTodayLimit
        )

        let usageRatio = monthlyBudget > 0 ? summary.monthSpent / monthlyBudget : 0
        let cappedUsage = min(max(usageRatio, 0), 1)
        let usagePercent = Int((usageRatio * 100).rounded())
        let weekPoints = HomeChartPointsBuilder.last7Days(from: summary.monthExpenses)

        let overdraftShield = OverdraftShieldPlanner.build(
            summary: summary,
            monthlyBudget: monthlyBudget,
            currentDailyLimit: activePlan?.effectiveDailyLimit()
        )
        let shouldShowOverdraftShield = overdraftShield?.hasAlert == true
            || (overdraftShield?.requiredDailyCut ?? 0) > 0.01

        let headerCard = HomeHeaderCardViewModel(
            summary: summary,
            displayedTodayLimit: effectiveTodayLimit,
            displayedDailyBalance: effectiveDailyBalance,
            isOverDailyNow: isOverDailyNow,
            crisisModeTitle: activePlan?.mode.title,
            usagePercent: usagePercent,
            cappedUsage: cappedUsage,
            weekPoints: weekPoints,
            currencyCode: settings.currencyCode
        )
        let crisisStatusCard = HomeCrisisStatusCardViewModel(
            activePlan: activePlan,
            isOverDaily: isOverDailyNow,
            deficit: abs(min(0, effectiveDailyBalance)),
            currentDailyLimit: effectiveTodayLimit,
            currencyCode: settings.currencyCode,
            canOpenPlanner: !crisisScenarios.isEmpty
        )
        let statsRow = HomeStatsRowViewModel(
            summary: summary,
            monthlyBudget: monthlyBudget,
            currencyCode: settings.currencyCode
        )
        let expensesList = HomeExpensesListViewModel(
            summary: summary,
            currencyCode: settings.currencyCode
        )
        let overdraftShieldCard: HomeOverdraftShieldCardViewModel? = shouldShowOverdraftShield
            ? overdraftShield.map { HomeOverdraftShieldCardViewModel(snapshot: $0, currencyCode: settings.currencyCode) }
            : nil

        return HomeViewState(
            summary: summary,
            monthlyBudget: monthlyBudget,
            activePlan: activePlan,
            crisisScenarios: crisisScenarios,
            currencyCode: settings.currencyCode,
            headerCard: headerCard,
            crisisStatusCard: crisisStatusCard,
            statsRow: statsRow,
            expensesList: expensesList,
            overdraftShieldCard: overdraftShieldCard
        )
    }

    private static func activeCrisisPlan(from data: Data, monthStart: Date) -> HomeCrisisPlan? {
        guard !data.isEmpty else { return nil }
        guard let plan = try? JSONDecoder().decode(HomeCrisisPlan.self, from: data) else {
            return nil
        }
        guard plan.matches(monthStart: monthStart) else { return nil }
        return plan
    }
}
