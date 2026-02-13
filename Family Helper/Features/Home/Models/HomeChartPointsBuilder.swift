import Foundation

enum HomeChartPointsBuilder {
    static func last7Days(
        from expenses: [Expense],
        now: Date = Date(),
        calendar: Calendar = .current
    ) -> [HomeDailySpendPoint] {
        let today = calendar.startOfDay(for: now)
        guard let startDay = calendar.date(byAdding: .day, value: -6, to: today) else { return [] }

        var totalsByDay: [Date: Double] = [:]
        for expense in expenses {
            let day = calendar.startOfDay(for: expense.date)
            guard day >= startDay && day <= today else { continue }
            totalsByDay[day, default: 0] += expense.amount
        }

        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset - 6, to: today) else { return nil }
            return HomeDailySpendPoint(date: day, amount: totalsByDay[day, default: 0])
        }
    }
}
