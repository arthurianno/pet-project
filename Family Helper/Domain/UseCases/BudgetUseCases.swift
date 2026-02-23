//
//  BudgetUseCases.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation

enum StartOverMode {
    case reconfigureBudget
    case cleanCurrentMonth
}

struct BudgetUseCases {
    private let repository: any BudgetRepository
    private let calendar: Calendar
    private let receiptCategoryClassifier: ReceiptCategoryClassifier

    init(
        repository: any BudgetRepository,
        calendar: Calendar = .current,
        receiptCategoryClassifier: ReceiptCategoryClassifier = ReceiptCategoryClassifier()
    ) {
        self.repository = repository
        self.calendar = calendar
        self.receiptCategoryClassifier = receiptCategoryClassifier
    }

    func ensureSettingsExists() {
        try? repository.ensureSettingsExists()
    }

    func saveMonthlyBudget(
        _ value: Double,
        currencyCode: String? = nil,
        monthStart: Date? = nil
    ) {
        guard value > 0 else { return }

        let start = monthStart
            ?? calendar.date(from: calendar.dateComponents([.year, .month], from: Date()))
            ?? Date()

        let code = (currencyCode?.trimmingCharacters(in: .whitespacesAndNewlines).uppercased())
            .flatMap { $0.isEmpty ? nil : $0 }
            ?? (Locale.current.currency?.identifier ?? "EUR")

        try? repository.updateMonthlyBudget(value, currencyCode: code, monthStart: start)
    }


    func resetCurrentMonth() {
        try? repository.resetMonthStartToCurrentMonth()
    }

    func startOver(mode: StartOverMode) {
        let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: Date())
        ) ?? Date()
        
        let currencyCode = (Locale.current.currency?.identifier ?? "RUB")

        try? repository.updateMonthlyBudget(0, currencyCode: currencyCode, monthStart: monthStart)

        guard mode == .cleanCurrentMonth else { return }

        guard let monthExpenses = try? repository.fetchCurrentMonthExpenses(), !monthExpenses.isEmpty else {
            return
        }
        try? repository.delete(expenses: monthExpenses)
    }

    @discardableResult
    func addExpense(amount: Double, category: String, note: String?, date: Date = Date()) -> Bool {
        guard amount > 0 else { return false }
        let sanitizedNote = sanitize(note)
        let finalNote = (sanitizedNote?.isEmpty == false) ? sanitizedNote : nil
        do {
            try repository.addExpense(amount: amount, date: date, category: category, note: finalNote)
            return true
        } catch {
            return false
        }
    }

    @discardableResult
    func addExpense(from receipt: ParsedReceipt) -> Bool {
        guard let amount = receipt.totalAmount, amount > 0 else { return false }

        let purchaseDate = receipt.purchaseDate ?? Date()
        let category = inferCategory(from: receipt).rawValue
        let note = buildReceiptNote(from: receipt)
        return addExpense(amount: amount, category: category, note: note, date: purchaseDate)
    }

    func delete(expenses: [Expense]) {
        guard !expenses.isEmpty else { return }
        try? repository.delete(expenses: expenses)
    }

    private func buildReceiptNote(from receipt: ParsedReceipt) -> String? {
        var lines: [String] = []

        if let merchant = sanitize(receipt.merchantName) {
            lines.append(merchant)
        }

        let place = sanitize(receipt.purchasePlace)
        let address = sanitize(receipt.merchantAddress)
        if let place {
            if let address, address.caseInsensitiveCompare(place) != .orderedSame {
                lines.append("\(place) · \(address)")
            } else {
                lines.append(place)
            }
        } else if let address {
            lines.append(address)
        }

        var sourceLine = receipt.source == .qr ? "Scanned receipt (QR)" : "Scanned receipt (Text)"
        if !receipt.items.isEmpty {
            sourceLine += " · items: \(receipt.items.count)"
        }
        lines.append(sourceLine)

        let metadataLines = buildReceiptMetadataLines(from: receipt)
        if !metadataLines.isEmpty {
            lines.append("")
            lines.append(contentsOf: metadataLines)
        }

        let value = lines
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return value.isEmpty ? nil : value
    }

    private func buildReceiptMetadataLines(from receipt: ParsedReceipt) -> [String] {
        var lines: [String] = ["[receipt_meta_v1]"]

        if let vat = receipt.vatTotalAmount {
            lines.append("vat_total=\(formatMetaAmount(vat))")
        }
        if let fn = sanitize(receipt.fiscalNumber) {
            lines.append("fn=\(fn)")
        }
        if let fd = sanitize(receipt.fiscalDocumentNumber) {
            lines.append("fd=\(fd)")
        }
        if let fp = sanitize(receipt.fiscalSign) {
            lines.append("fp=\(fp)")
        }

        lines.append("items_count=\(receipt.items.count)")

        if !receipt.items.isEmpty {
            for item in receipt.items.prefix(30) {
                let name = item.name
                    .replacingOccurrences(of: "|", with: "/")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { continue }

                var payload = "item=\(name)|\(formatMetaAmount(item.amount))"
                if let vat = item.vatAmount {
                    payload += "|\(formatMetaAmount(vat))"
                }
                lines.append(payload)
            }
        }

        return lines
    }

    private func formatMetaAmount(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func inferCategory(from receipt: ParsedReceipt) -> ExpenseCategory {
        receiptCategoryClassifier.classify(receipt)
    }

    private func sanitize(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
