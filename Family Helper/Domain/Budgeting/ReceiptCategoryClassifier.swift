import Foundation

struct ReceiptCategoryClassifier {
    func classify(_ receipt: ParsedReceipt) -> ExpenseCategory {
        let bag = searchableBag(from: receipt)
        guard !bag.isEmpty else { return .other }

        if bag.containsAny(diningKeywords) {
            return .dining
        }
        if bag.containsAny(transportKeywords) {
            return .transport
        }
        if bag.containsAny(homeKeywords) {
            return .home
        }
        if bag.containsAny(groceriesKeywords) {
            return .groceries
        }
        return .other
    }

    private func searchableBag(from receipt: ParsedReceipt) -> String {
        let merged = [
            cleaned(receipt.merchantName),
            cleaned(receipt.purchasePlace),
            cleaned(receipt.merchantAddress),
            cleaned(receipt.items.map(\.name).joined(separator: " "))
        ]
        .compactMap { $0 }
        .joined(separator: " ")

        return normalize(merged)
    }

    private func cleaned(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    private func normalize(_ text: String) -> String {
        let lowered = text
            .lowercased()
            .replacingOccurrences(of: "ё", with: "е")

        let allowed = CharacterSet.alphanumerics.union(.whitespacesAndNewlines)
        let normalized = lowered.unicodeScalars
            .map { allowed.contains($0) ? String($0) : " " }
            .joined()
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return normalized
    }

    private let groceriesKeywords: [String] = [
        "ашан", "auchan",
        "вкусвилл", "перекресток", "пятерочка", "пятерка",
        "магнит", "лента", "дикси", "окей", "globus", "spar",
        "supermarket", "grocery", "продукт", "магазин", "market",
        "metro cash", "fix price",
        "молоко", "хлеб", "сыр", "яйца", "кефир", "творог"
    ]

    private let diningKeywords: [String] = [
        "кафе", "кофе", "кофейня", "ресторан", "бар",
        "coffee", "restaurant", "burger", "pizza", "delivery"
    ]

    private let transportKeywords: [String] = [
        "азс", "заправ", "fuel", "diesel", "бензин",
        "такси", "taxi", "metro", "метро",
        "bus", "автобус", "tram", "трамвай",
        "парковк", "parking", "carsharing", "каршеринг"
    ]

    private let homeKeywords: [String] = [
        "ikea", "leroy", "леруа", "obi", "hoff",
        "ремонт", "мебел", "быт", "интерьер", "дом"
    ]
}

private extension String {
    func containsAny(_ values: [String]) -> Bool {
        values.contains(where: self.contains)
    }
}
