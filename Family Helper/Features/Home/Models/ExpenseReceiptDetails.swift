import Foundation

struct ExpenseReceiptItem: Identifiable, Equatable {
    let id = UUID()
    let name: String
    let amount: Double
    let vat: Double?
}

struct ExpenseReceiptDetails {
    var merchant: String?
    var place: String?
    var address: String?
    var source: String?
    var itemsCount: Int
    var items: [ExpenseReceiptItem]
    var vatTotal: Double?
    var fn: String?
    var fd: String?
    var fp: String?

    var isReceipt: Bool {
        source != nil || !items.isEmpty || fn != nil || fd != nil || fp != nil
    }
}

enum ExpenseReceiptDetailsParser {
    static func parse(note: String?) -> ExpenseReceiptDetails {
        guard
            let note,
            !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return ExpenseReceiptDetails(itemsCount: 0, items: [])
        }

        let lines = note
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !lines.isEmpty else {
            return ExpenseReceiptDetails(itemsCount: 0, items: [])
        }

        var result = ExpenseReceiptDetails(itemsCount: 0, items: [])
        let metadataIndex = lines.firstIndex(of: "[receipt_meta_v1]")
        let baseLines = metadataIndex.map { Array(lines[..<$0]) } ?? lines

        if let sourceLine = baseLines.first(where: { $0.lowercased().contains("scanned receipt") }) {
            result.source = sourceLine
            if let count = parseItemsCount(from: sourceLine) {
                result.itemsCount = count
            }
        }

        let contentLines = baseLines.filter { !$0.lowercased().contains("scanned receipt") }
        if let first = contentLines.first {
            result.merchant = first
        }
        if contentLines.count > 1 {
            let second = contentLines[1]
            let chunks = second.split(separator: "·", maxSplits: 1, omittingEmptySubsequences: true)
            if chunks.count == 2 {
                result.place = String(chunks[0]).trimmingCharacters(in: .whitespacesAndNewlines)
                result.address = String(chunks[1]).trimmingCharacters(in: .whitespacesAndNewlines)
            } else {
                result.address = second
            }
        }

        guard let metadataIndex else {
            return result
        }

        for line in lines[(metadataIndex + 1)...] {
            if line.hasPrefix("vat_total=") {
                result.vatTotal = parseDouble(from: line.replacingOccurrences(of: "vat_total=", with: ""))
            } else if line.hasPrefix("fn=") {
                result.fn = line.replacingOccurrences(of: "fn=", with: "")
            } else if line.hasPrefix("fd=") {
                result.fd = line.replacingOccurrences(of: "fd=", with: "")
            } else if line.hasPrefix("fp=") {
                result.fp = line.replacingOccurrences(of: "fp=", with: "")
            } else if line.hasPrefix("items_count=") {
                result.itemsCount = Int(line.replacingOccurrences(of: "items_count=", with: "")) ?? result.itemsCount
            } else if line.hasPrefix("item="), let item = parseItem(line) {
                result.items.append(item)
            }
        }

        if result.itemsCount == 0, !result.items.isEmpty {
            result.itemsCount = result.items.count
        }

        return result
    }

    private static func parseItem(_ line: String) -> ExpenseReceiptItem? {
        let payload = line.replacingOccurrences(of: "item=", with: "")
        let parts = payload.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count >= 2 else { return nil }

        let name = String(parts[0]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return nil }
        guard let amount = parseDouble(from: String(parts[1])) else { return nil }
        let vat = parts.count > 2 ? parseDouble(from: String(parts[2])) : nil

        return ExpenseReceiptItem(name: name, amount: amount, vat: vat)
    }

    private static func parseDouble(from value: String) -> Double? {
        let normalized = value.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }

    private static func parseItemsCount(from sourceLine: String) -> Int? {
        let pattern = #"items:\s*([0-9]+)"#
        guard
            let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
            let match = regex.firstMatch(in: sourceLine, range: NSRange(sourceLine.startIndex..., in: sourceLine)),
            let range = Range(match.range(at: 1), in: sourceLine)
        else {
            return nil
        }
        return Int(sourceLine[range])
    }
}
