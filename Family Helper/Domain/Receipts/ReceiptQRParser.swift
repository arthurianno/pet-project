import Foundation

struct ReceiptQRParser {
    private let dateParsers: [DateFormatter] = {
        let formats = ["yyyyMMdd'T'HHmm", "yyyyMMdd'T'HHmmss"]
        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = .current
            formatter.dateFormat = format
            return formatter
        }
    }()

    func parse(_ payload: String) -> ParsedReceipt? {
        let trimmed = payload.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let query = extractQueryString(from: trimmed)
        let fields = parseFields(from: query)
        guard !fields.isEmpty else { return nil }

        let knownFieldsCount = ["t", "s", "fn", "i", "fp", "n"]
            .reduce(into: 0) { partialResult, key in
                if fields[key] != nil {
                    partialResult += 1
                }
            }
        guard knownFieldsCount > 0 else { return nil }

        let purchaseDate = fields["t"].flatMap(parseDate)
        let totalAmount = fields["s"].flatMap(parseAmount)
        let operationType = fields["n"].flatMap(Int.init)

        return ParsedReceipt(
            source: .qr,
            rawPayload: trimmed,
            purchaseDate: purchaseDate,
            totalAmount: totalAmount,
            vatTotalAmount: nil,
            merchantName: nil,
            purchasePlace: nil,
            merchantAddress: nil,
            fiscalNumber: fields["fn"],
            fiscalDocumentNumber: fields["i"],
            fiscalSign: fields["fp"],
            operationType: operationType,
            items: []
        )
    }

    private func extractQueryString(from raw: String) -> String {
        if let components = URLComponents(string: raw),
           let query = components.query,
           !query.isEmpty {
            return query
        }

        if let questionMarkIndex = raw.firstIndex(of: "?") {
            let queryStart = raw.index(after: questionMarkIndex)
            return String(raw[queryStart...])
        }

        if raw.hasPrefix("ST00012|"), let separator = raw.firstIndex(of: "|") {
            let next = raw.index(after: separator)
            if next < raw.endIndex {
                return String(raw[next...])
            }
        }

        return raw
    }

    private func parseFields(from rawQuery: String) -> [String: String] {
        let pairs = rawQuery.split(whereSeparator: { $0 == "&" || $0 == ";" })
        var fields: [String: String] = [:]

        for pair in pairs {
            let chunks = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard chunks.count == 2 else { continue }

            let key = String(chunks[0]).removingPercentEncoding?.lowercased() ?? String(chunks[0]).lowercased()
            let value = String(chunks[1]).removingPercentEncoding ?? String(chunks[1])

            guard !key.isEmpty, !value.isEmpty else { continue }
            fields[key] = value
        }

        return fields
    }

    private func parseAmount(_ raw: String) -> Double? {
        Double(raw.replacingOccurrences(of: ",", with: "."))
    }

    private func parseDate(_ raw: String) -> Date? {
        for parser in dateParsers {
            if let date = parser.date(from: raw) {
                return date
            }
        }
        return nil
    }
}
