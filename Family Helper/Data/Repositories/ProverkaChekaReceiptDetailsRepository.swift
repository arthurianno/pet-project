import Foundation

struct ProverkaChekaAPIConfiguration {
    let token: String
    let endpoint: URL

    static func fromEnvironment(processInfo: ProcessInfo = .processInfo) -> ProverkaChekaAPIConfiguration? {
        let env = processInfo.environment
        let token = (env["PROVERKACHEKA_API_TOKEN"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else { return nil }

        let endpointText = env["PROVERKACHEKA_API_URL"] ?? "https://proverkacheka.com/api/v1/check/get"
        guard let endpoint = URL(string: endpointText) else { return nil }

        return ProverkaChekaAPIConfiguration(token: token, endpoint: endpoint)
    }
}

struct ProverkaChekaReceiptDetailsRepository: ReceiptDetailsRepository {
    private let configuration: ProverkaChekaAPIConfiguration
    private let session: URLSession
    private let retries = 4
    private let pollDelay: UInt64 = 1_300_000_000
    private let ticketDateParsers: [DateFormatter] = {
        let formats = [
            "dd.MM.yyyy HH:mm:ss",
            "dd.MM.yyyy HH:mm",
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ss"
        ]

        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = .current
            formatter.dateFormat = format
            return formatter
        }
    }()

    init(configuration: ProverkaChekaAPIConfiguration, session: URLSession = .shared) {
        self.configuration = configuration
        self.session = session
    }

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        guard let qrRaw = makeQRRaw(from: qrReceipt) else { return nil }

        for attempt in 0..<retries {
            let (data, statusCode) = try await send(qrRaw: qrRaw)
            guard statusCode == 200 else {
                if statusCode == 429 && attempt < retries - 1 {
                    try await Task.sleep(nanoseconds: pollDelay)
                    continue
                }
                return nil
            }

            guard
                let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                let code = intValue(root["code"])
            else {
                return nil
            }

            switch code {
            case 1:
                return mapSuccess(root: root, fallback: qrReceipt)
            case 2, 4:
                if attempt < retries - 1 {
                    try await Task.sleep(nanoseconds: pollDelay)
                    continue
                }
                return nil
            case 0, 3, 5:
                return nil
            default:
                return nil
            }
        }

        return nil
    }

    private func send(qrRaw: String) async throws -> (Data, Int) {
        var request = URLRequest(url: configuration.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "token": configuration.token,
            "qrraw": qrRaw
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, http.statusCode)
    }

    private func mapSuccess(root: [String: Any], fallback: ParsedReceipt) -> ParsedReceipt? {
        guard
            let data = root["data"] as? [String: Any],
            let json = data["json"] as? [String: Any]
        else {
            return nil
        }

        let items = extractItems(from: json)

        return ParsedReceipt(
            source: .qr,
            rawPayload: fallback.rawPayload,
            purchaseDate: extractDate(from: json) ?? fallback.purchaseDate,
            totalAmount: extractMoney(from: json["totalSum"]) ?? fallback.totalAmount,
            vatTotalAmount: extractVatTotal(from: json),
            merchantName: (json["user"] as? String)?.nilIfBlank ?? fallback.merchantName,
            purchasePlace: (json["retailPlace"] as? String)?.nilIfBlank ?? fallback.purchasePlace,
            merchantAddress: (json["retailPlaceAddres"] as? String)?.nilIfBlank
                ?? (json["retailPlaceAddress"] as? String)?.nilIfBlank
                ?? fallback.merchantAddress,
            fiscalNumber: stringify(json["fiscalDriveNumber"]) ?? fallback.fiscalNumber,
            fiscalDocumentNumber: stringify(json["fiscalDocumentNumber"]) ?? fallback.fiscalDocumentNumber,
            fiscalSign: stringify(json["fiscalSign"]) ?? fallback.fiscalSign,
            operationType: intValue(json["operationType"]) ?? fallback.operationType,
            items: items
        )
    }

    private func extractItems(from json: [String: Any]) -> [ReceiptItem] {
        guard let rawItems = json["items"] as? [[String: Any]] else { return [] }

        return rawItems.compactMap { item in
            let name = (item["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !name.isEmpty else { return nil }

            let quantity = doubleValue(item["quantity"]) ?? 1
            let sum = extractMoney(from: item["sum"])
            let price = extractMoney(from: item["price"])
            let amount = sum ?? ((price ?? 0) * quantity)
            guard amount > 0 else { return nil }

            return ReceiptItem(
                name: name,
                amount: amount,
                vatAmount: extractVatTotal(from: item)
            )
        }
    }

    private func extractDate(from json: [String: Any]) -> Date? {
        if let timestamp = doubleValue(json["ticketDate"]) {
            if timestamp > 1_000_000_000_000 {
                return Date(timeIntervalSince1970: timestamp / 1000.0)
            }
            return Date(timeIntervalSince1970: timestamp)
        }

        guard let raw = (json["ticketDate"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return nil
        }

        for parser in ticketDateParsers {
            if let date = parser.date(from: raw) {
                return date
            }
        }
        return nil
    }

    private func extractVatTotal(from dictionary: [String: Any]) -> Double? {
        let vatValues = dictionary
            .filter { $0.key.lowercased().hasPrefix("nds") || $0.key.lowercased().hasPrefix("vat") }
            .compactMap { extractMoney(from: $0.value) }

        guard !vatValues.isEmpty else { return nil }
        return vatValues.reduce(0, +)
    }

    private func extractMoney(from value: Any?) -> Double? {
        switch value {
        case let text as String:
            let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !normalized.isEmpty else { return nil }
            guard let parsed = Double(normalized.replacingOccurrences(of: ",", with: ".")) else { return nil }
            if normalized.contains(".") || normalized.contains(",") {
                return parsed
            }
            return parsed / 100.0
        default:
            guard let raw = doubleValue(value) else { return nil }
            return raw / 100.0
        }
    }

    private func doubleValue(_ value: Any?) -> Double? {
        switch value {
        case let number as NSNumber:
            return number.doubleValue
        case let text as String:
            return Double(text.replacingOccurrences(of: ",", with: "."))
        default:
            return nil
        }
    }

    private func intValue(_ value: Any?) -> Int? {
        switch value {
        case let number as NSNumber:
            return number.intValue
        case let text as String:
            return Int(text)
        default:
            return nil
        }
    }

    private func stringify(_ value: Any?) -> String? {
        switch value {
        case let text as String:
            return text.nilIfBlank
        case let number as NSNumber:
            return String(number.int64Value)
        default:
            return nil
        }
    }

    private func makeQRRaw(from receipt: ParsedReceipt) -> String? {
        if let normalized = extractQuery(from: receipt.rawPayload), !normalized.isEmpty {
            return normalized
        }

        guard
            let fn = receipt.fiscalNumber?.nilIfBlank,
            let fd = receipt.fiscalDocumentNumber?.nilIfBlank,
            let fp = receipt.fiscalSign?.nilIfBlank,
            let total = receipt.totalAmount
        else {
            return nil
        }

        let n = receipt.operationType ?? 1
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyyMMdd'T'HHmm"
        let t = formatter.string(from: receipt.purchaseDate ?? Date())
        let s = String(format: "%.2f", total)

        return "t=\(t)&s=\(s)&fn=\(fn)&i=\(fd)&fp=\(fp)&n=\(n)"
    }

    private func extractQuery(from raw: String) -> String? {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }

        if let components = URLComponents(string: value), let query = components.query, !query.isEmpty {
            return query
        }

        if let index = value.firstIndex(of: "?") {
            return String(value[value.index(after: index)...])
        }

        if value.contains("fn=") && value.contains("fp=") {
            return value
        }

        return nil
    }
}

struct ChainedReceiptDetailsRepository: ReceiptDetailsRepository {
    private let repositories: [any ReceiptDetailsRepository]

    init(repositories: [any ReceiptDetailsRepository]) {
        self.repositories = repositories
    }

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        for repository in repositories {
            do {
                if let parsed = try await repository.fetchDetails(for: qrReceipt) {
                    return parsed
                }
            } catch {
                continue
            }
        }
        return nil
    }
}

private extension String {
    var nilIfBlank: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
