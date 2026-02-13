import Foundation

struct HomeDailySpendPoint: Identifiable {
    let date: Date
    let amount: Double

    var id: Date { date }
}
