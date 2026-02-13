import Foundation

struct FNSAPIConfiguration {
    let phone: String
    let password: String
    let deviceID: String
    let deviceOS: String
    let baseURL: URL

    static func fromEnvironment(
        processInfo: ProcessInfo = .processInfo,
        userDefaults: UserDefaults = .standard
    ) -> FNSAPIConfiguration? {
        let env = processInfo.environment

        let phone = (env["FNS_RECEIPT_PHONE"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let password = (env["FNS_RECEIPT_PASSWORD"] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !phone.isEmpty, !password.isEmpty else { return nil }

        let storedDeviceID = userDefaults.string(forKey: "familyhelper.fns.deviceid")
        let deviceID = storedDeviceID ?? UUID().uuidString
        if storedDeviceID == nil {
            userDefaults.set(deviceID, forKey: "familyhelper.fns.deviceid")
        }

        let deviceOS = env["FNS_RECEIPT_DEVICE_OS"] ?? "iOS"
        let defaultBase = "https://proverkacheka.nalog.ru:9999"
        let baseURL = URL(string: env["FNS_RECEIPT_BASE_URL"] ?? defaultBase) ?? URL(string: defaultBase)!

        return FNSAPIConfiguration(
            phone: phone,
            password: password,
            deviceID: deviceID,
            deviceOS: deviceOS,
            baseURL: baseURL
        )
    }
}

struct FNSReceiptDetailsRepository: ReceiptDetailsRepository {
    private let configuration: FNSAPIConfiguration
    private let session: URLSession
    private let ticketPollRetries = 4
    private let ticketPollDelay: UInt64 = 1_000_000_000
    private let dateParsers: [DateFormatter] = {
        let formats = [
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ssZ",
            "yyyy-MM-dd'T'HH:mm:ssXXXXX",
            "yyyy-MM-dd'T'HH:mm"
        ]

        return formats.map { format in
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = .current
            formatter.dateFormat = format
            return formatter
        }
    }()

    init(
        configuration: FNSAPIConfiguration,
        session: URLSession = .shared
    ) {
        self.configuration = configuration
        self.session = session
    }

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        guard let request = FNSRequestPayload.from(qrReceipt) else { return nil }

        let (_, searchStatusCode) = try await send(request: makeSearchRequest(payload: request))
        guard searchStatusCode == 200 || searchStatusCode == 202 || searchStatusCode == 204 else {
            return nil
        }

        for attempt in 0..<ticketPollRetries {
            do {
                let (data, statusCode) = try await send(request: makeTicketRequest(payload: request))
                if statusCode == 200 {
                    return parseTicketResponse(data: data, fallback: qrReceipt)
                }
                if statusCode == 202 {
                    if attempt < ticketPollRetries - 1 {
                        try await Task.sleep(nanoseconds: ticketPollDelay)
                    }
                    continue
                }
                if statusCode == 404 {
                    return nil
                }
                return nil
            } catch {
                if attempt < ticketPollRetries - 1 {
                    try await Task.sleep(nanoseconds: 800_000_000)
                    continue
                }
                throw error
            }
        }

        return nil
    }

    private func makeSearchRequest(payload: FNSRequestPayload) -> URLRequest {
        let components = makeComponents(
            path: "/v1/ofds/*/inns/*/fss/\(payload.fiscalNumber)/operations/\(payload.operationType)/tickets/\(payload.fiscalDocumentNumber)",
            queryItems: [
            URLQueryItem(name: "fiscalSign", value: payload.fiscalSign),
            URLQueryItem(name: "date", value: payload.dateString),
            URLQueryItem(name: "sum", value: String(payload.totalMinor))
        ])

        return makeRequest(url: components?.url ?? configuration.baseURL)
    }

    private func makeTicketRequest(payload: FNSRequestPayload) -> URLRequest {
        let components = makeComponents(
            path: "/v1/inns/*/kkts/*/fss/\(payload.fiscalNumber)/tickets/\(payload.fiscalDocumentNumber)",
            queryItems: [
            URLQueryItem(name: "fiscalSign", value: payload.fiscalSign),
            URLQueryItem(name: "sendToEmail", value: "no")
        ])

        return makeRequest(url: components?.url ?? configuration.baseURL)
    }

    private func makeComponents(path: String, queryItems: [URLQueryItem]) -> URLComponents? {
        var components = URLComponents(url: configuration.baseURL, resolvingAgainstBaseURL: false)
        components?.path = path
        components?.queryItems = queryItems
        return components
    }

    private func makeRequest(url: URL) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(configuration.deviceID, forHTTPHeaderField: "Device-Id")
        request.setValue(configuration.deviceOS, forHTTPHeaderField: "Device-OS")
        request.setValue(makeAuthorizationValue(), forHTTPHeaderField: "Authorization")
        return request
    }

    private func makeAuthorizationValue() -> String {
        let raw = "\(configuration.phone):\(configuration.password)"
        let encoded = Data(raw.utf8).base64EncodedString()
        return "Basic \(encoded)"
    }

    private func send(request: URLRequest) async throws -> (Data, Int) {
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        return (data, http.statusCode)
    }

    private func parseTicketResponse(data: Data, fallback: ParsedReceipt) -> ParsedReceipt? {
        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let receipt = extractReceipt(from: json)
        else {
            return nil
        }

        return ParsedReceipt(
            source: .qr,
            rawPayload: fallback.rawPayload,
            purchaseDate: extractDate(from: receipt) ?? fallback.purchaseDate,
            totalAmount: extractMoney(from: receipt["totalSum"]) ?? fallback.totalAmount,
            vatTotalAmount: extractVatTotal(from: receipt),
            merchantName: (receipt["user"] as? String)?.nilIfEmpty ?? (receipt["retailPlace"] as? String)?.nilIfEmpty,
            purchasePlace: (receipt["retailPlace"] as? String)?.nilIfEmpty ?? (receipt["user"] as? String)?.nilIfEmpty,
            merchantAddress: (receipt["retailPlaceAddress"] as? String)?.nilIfEmpty,
            fiscalNumber: (receipt["fiscalDriveNumber"] as? String)?.nilIfEmpty ?? fallback.fiscalNumber,
            fiscalDocumentNumber: stringifyInt(receipt["fiscalDocumentNumber"]) ?? fallback.fiscalDocumentNumber,
            fiscalSign: stringifyInt(receipt["fiscalSign"]) ?? fallback.fiscalSign,
            operationType: fallback.operationType,
            items: extractItems(from: receipt)
        )
    }

    private func extractReceipt(from root: [String: Any]) -> [String: Any]? {
        if
            let document = root["document"] as? [String: Any],
            let receipt = document["receipt"] as? [String: Any] {
            return receipt
        }

        if let receipt = root["receipt"] as? [String: Any] {
            return receipt
        }

        return nil
    }

    private func extractItems(from receipt: [String: Any]) -> [ReceiptItem] {
        guard let items = receipt["items"] as? [[String: Any]] else { return [] }

        return items.compactMap { item in
            let name = (item["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            guard !name.isEmpty else { return nil }

            let sum = extractMoney(from: item["sum"])
            let price = extractMoney(from: item["price"])
            let quantity = extractDouble(from: item["quantity"])
            let amount = sum ?? ((price ?? 0) * (quantity ?? 1))
            guard amount > 0 else { return nil }

            let vat = extractVatTotal(from: item)

            return ReceiptItem(
                name: name,
                amount: amount,
                vatAmount: vat
            )
        }
    }

    private func extractVatTotal(from dictionary: [String: Any]) -> Double? {
        let vatValues = dictionary
            .filter {
                let key = $0.key.lowercased()
                return key.hasPrefix("nds") || key.hasPrefix("vat")
            }
            .compactMap { extractMoney(from: $0.value) }

        guard !vatValues.isEmpty else { return nil }
        return vatValues.reduce(0, +)
    }

    private func extractDate(from receipt: [String: Any]) -> Date? {
        if let timestamp = extractDouble(from: receipt["dateTime"]) {
            if timestamp > 1_000_000_000_000 {
                return Date(timeIntervalSince1970: timestamp / 1000.0)
            }
            return Date(timeIntervalSince1970: timestamp)
        }

        guard let text = (receipt["dateTime"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !text.isEmpty
        else {
            return nil
        }

        for parser in dateParsers {
            if let date = parser.date(from: text) {
                return date
            }
        }

        return nil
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
            guard let raw = extractDouble(from: value) else { return nil }
            return raw / 100.0
        }
    }

    private func extractDouble(from value: Any?) -> Double? {
        switch value {
        case let number as NSNumber:
            return number.doubleValue
        case let text as String:
            return Double(text.replacingOccurrences(of: ",", with: "."))
        default:
            return nil
        }
    }

    private func stringifyInt(_ value: Any?) -> String? {
        switch value {
        case let number as NSNumber:
            return String(number.int64Value)
        case let text as String:
            return text.nilIfEmpty
        default:
            return nil
        }
    }
}

private struct FNSRequestPayload {
    let fiscalNumber: String
    let fiscalDocumentNumber: String
    let fiscalSign: String
    let operationType: Int
    let dateString: String
    let totalMinor: Int

    static func from(_ receipt: ParsedReceipt) -> FNSRequestPayload? {
        guard
            let fiscalNumber = receipt.fiscalNumber?.trimmingCharacters(in: .whitespacesAndNewlines),
            let fiscalDocumentNumber = receipt.fiscalDocumentNumber?.trimmingCharacters(in: .whitespacesAndNewlines),
            let fiscalSign = receipt.fiscalSign?.trimmingCharacters(in: .whitespacesAndNewlines),
            let totalAmount = receipt.totalAmount,
            totalAmount > 0,
            !fiscalNumber.isEmpty,
            !fiscalDocumentNumber.isEmpty,
            !fiscalSign.isEmpty
        else {
            return nil
        }

        let operationType = receipt.operationType ?? 1
        let totalMinor = Int((totalAmount * 100).rounded())
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        let date = receipt.purchaseDate ?? Date()
        let dateString = formatter.string(from: date)

        return FNSRequestPayload(
            fiscalNumber: fiscalNumber,
            fiscalDocumentNumber: fiscalDocumentNumber,
            fiscalSign: fiscalSign,
            operationType: operationType,
            dateString: dateString,
            totalMinor: totalMinor
        )
    }
}

private extension String {
    var nilIfEmpty: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}
