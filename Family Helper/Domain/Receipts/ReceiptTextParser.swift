import Foundation

struct ReceiptTextParser {
    private let dateParsers: [DateFormatter] = {
        let formats = [
            "dd.MM.yyyy HH:mm:ss",
            "dd.MM.yyyy HH:mm",
            "yyyy-MM-dd HH:mm:ss"
        ]

        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = .current
            formatter.dateFormat = format
            return formatter
        }
    }()

    private let totalKeywords = ["итог", "итого", "к оплате", "всего", "total", "sum"]
    private let technicalKeywords = [
        "кассовый чек", "чек", "инн", "ккт", "рн ккт", "фн", "фд", "фп", "кассир",
        "смена", "сайт", "тел.", "email", "сн", "штрих", "qr"
    ]
    private let placeKeywords = ["место расчетов", "место расчета", "место покупки", "торговый объект", "магазин"]
    private let addressKeywords = ["адрес", "ул.", "улица", "пр-т", "просп", "д.", "дом", "город", "г."]

    func parse(_ rawText: String) -> ParsedReceipt? {
        let lines = normalize(rawText)
        guard !lines.isEmpty else { return nil }

        let items = extractItems(from: lines)
        let total = extractTotal(from: lines) ?? fallbackTotal(from: items)
        let vatTotal = extractVatTotal(from: lines)
        let merchantName = extractMerchantName(from: lines)
        let purchasePlace = extractPurchasePlace(from: lines)
        let address = extractAddress(from: lines)
        let purchaseDate = extractDate(from: lines)
        let hasMeaningfulData =
            total != nil ||
            !items.isEmpty ||
            vatTotal != nil ||
            address != nil ||
            purchasePlace != nil ||
            purchaseDate != nil

        guard hasMeaningfulData else { return nil }

        return ParsedReceipt(
            source: .text,
            rawPayload: rawText,
            purchaseDate: purchaseDate,
            totalAmount: total,
            vatTotalAmount: vatTotal,
            merchantName: merchantName,
            purchasePlace: purchasePlace,
            merchantAddress: address,
            fiscalNumber: nil,
            fiscalDocumentNumber: nil,
            fiscalSign: nil,
            operationType: nil,
            items: items
        )
    }

    private func normalize(_ text: String) -> [String] {
        text
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private func extractItems(from lines: [String]) -> [ReceiptItem] {
        var result: [ReceiptItem] = []

        for line in lines {
            let lowercased = line.lowercased()
            if containsAny(lowercased, from: totalKeywords) { continue }
            if containsAny(lowercased, from: technicalKeywords) { continue }
            if containsAny(lowercased, from: placeKeywords) { continue }
            if lowercased.hasPrefix("ндс") { continue }

            let pair = splitTabularItemLine(line) ?? splitItemLine(line)
            guard let (rawName, rawAmount) = pair else { continue }
            let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard name.count >= 2 else { continue }

            guard let amount = parseAmount(rawAmount), amount > 0 else { continue }
            let vatAmount = extractVatAmount(from: line)

            result.append(
                ReceiptItem(
                    name: name,
                    amount: amount,
                    vatAmount: vatAmount
                )
            )
        }

        return result
    }

    private func splitTabularItemLine(_ line: String) -> (String, String)? {
        let tabColumns = line
            .split(separator: "\t")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if let parsed = parseTabularColumns(tabColumns) {
            return parsed
        }

        let normalized = line.replacingOccurrences(of: "  ", with: "\t")
        let whitespaceColumns = normalized
            .split(separator: "\t")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return parseTabularColumns(whitespaceColumns)
    }

    private func parseTabularColumns(_ columns: [String]) -> (String, String)? {
        guard columns.count >= 3 else { return nil }

        let maybeAmount = columns.last ?? ""
        guard parseAmount(maybeAmount) != nil else { return nil }

        var nameIndex = 0
        if let first = columns.first, Int(first) != nil, columns.count >= 2 {
            nameIndex = 1
        }

        let rawName = columns[nameIndex]
        return (rawName, maybeAmount)
    }

    private func splitItemLine(_ line: String) -> (String, String)? {
        let regexPattern = #"^(.+?)\s+([0-9]+[.,][0-9]{1,2})$"#
        guard let regex = try? NSRegularExpression(pattern: regexPattern) else { return nil }

        let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
        guard let match = regex.firstMatch(in: line, range: nsRange), match.numberOfRanges == 3 else {
            return nil
        }

        guard
            let nameRange = Range(match.range(at: 1), in: line),
            let amountRange = Range(match.range(at: 2), in: line)
        else {
            return nil
        }

        return (String(line[nameRange]), String(line[amountRange]))
    }

    private func extractTotal(from lines: [String]) -> Double? {
        for line in lines {
            let lowercased = line.lowercased()
            guard containsAny(lowercased, from: totalKeywords) else { continue }
            if let amount = extractLastAmount(from: line) {
                return amount
            }
        }

        return nil
    }

    private func fallbackTotal(from items: [ReceiptItem]) -> Double? {
        guard !items.isEmpty else { return nil }
        return items.reduce(0) { $0 + $1.amount }
    }

    private func extractVatTotal(from lines: [String]) -> Double? {
        let vatLines = lines.filter { line in
            let lowercased = line.lowercased()
            return lowercased.contains("ндс") && !lowercased.contains("без ндс")
        }

        let values = vatLines.compactMap(extractLastAmount)
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +)
    }

    private func extractMerchantName(from lines: [String]) -> String? {
        let legalPrefixes = ["ооо", "ип", "зао", "ао", "пао", "llc", "ltd"]

        if let legalLine = lines.first(where: { line in
            let lowercased = line.lowercased()
            return legalPrefixes.contains(where: lowercased.contains)
        }) {
            return legalLine
        }

        return lines.first(where: { line in
            let lowercased = line.lowercased()
            guard !containsAny(lowercased, from: technicalKeywords) else { return false }
            guard !containsAny(lowercased, from: addressKeywords) else { return false }
            guard !containsAny(lowercased, from: totalKeywords) else { return false }
            return line.rangeOfCharacter(from: CharacterSet.letters) != nil
        })
    }

    private func extractPurchasePlace(from lines: [String]) -> String? {
        for line in lines {
            let lowercased = line.lowercased()
            guard containsAny(lowercased, from: placeKeywords) else { continue }

            if let value = line.components(separatedBy: ":").dropFirst().first?.trimmingCharacters(in: .whitespacesAndNewlines),
               !value.isEmpty {
                return value
            }
            return line
        }

        return nil
    }

    private func extractAddress(from lines: [String]) -> String? {
        for line in lines {
            let lowercased = line.lowercased()
            if containsAny(lowercased, from: addressKeywords) {
                if let value = line.components(separatedBy: ":").dropFirst().first?.trimmingCharacters(in: .whitespacesAndNewlines),
                   !value.isEmpty {
                    return value
                }
                return line
            }
        }
        return nil
    }

    private func extractDate(from lines: [String]) -> Date? {
        let datePattern = #"\b\d{2}[./-]\d{2}[./-]\d{2,4}\s+\d{2}:\d{2}(?::\d{2})?\b"#
        guard let regex = try? NSRegularExpression(pattern: datePattern) else { return nil }

        for line in lines {
            let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
            guard let match = regex.firstMatch(in: line, range: nsRange),
                  let range = Range(match.range, in: line)
            else {
                continue
            }

            let rawDate = String(line[range]).replacingOccurrences(of: "-", with: ".").replacingOccurrences(of: "/", with: ".")
            for parser in dateParsers {
                if let date = parser.date(from: rawDate) {
                    return date
                }
            }
        }

        return nil
    }

    private func extractVatAmount(from line: String) -> Double? {
        guard line.lowercased().contains("ндс") else { return nil }
        return extractLastAmount(from: line)
    }

    private func extractLastAmount(from line: String) -> Double? {
        let pattern = #"[0-9]+[.,][0-9]{1,2}"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }

        let nsRange = NSRange(line.startIndex..<line.endIndex, in: line)
        let matches = regex.matches(in: line, range: nsRange)
        guard let last = matches.last, let range = Range(last.range, in: line) else { return nil }

        return parseAmount(String(line[range]))
    }

    private func parseAmount(_ raw: String) -> Double? {
        Double(raw.replacingOccurrences(of: ",", with: "."))
    }

    private func containsAny(_ value: String, from keywords: [String]) -> Bool {
        keywords.contains(where: value.contains)
    }
}
