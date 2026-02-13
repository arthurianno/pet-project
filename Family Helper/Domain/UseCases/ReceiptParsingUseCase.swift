import Foundation

struct RemoteReceiptParsingWarning: Equatable {
    let reason: RemoteReceiptBlockReason
}

struct ReceiptParsingWithRemoteOutcome {
    let parsed: ParsedReceipt?
    let warning: RemoteReceiptParsingWarning?
}

struct ReceiptParsingUseCase {
    private let qrParser: ReceiptQRParser
    private let textParser: ReceiptTextParser
    private let detailsRepository: (any ReceiptDetailsRepository)?

    init(
        qrParser: ReceiptQRParser = ReceiptQRParser(),
        textParser: ReceiptTextParser = ReceiptTextParser(),
        detailsRepository: (any ReceiptDetailsRepository)? = nil
    ) {
        self.qrParser = qrParser
        self.textParser = textParser
        self.detailsRepository = detailsRepository
    }

    func parse(qrPayload: String?, fallbackReceiptText: String? = nil) -> ParsedReceipt? {
        let parsedQR = qrPayload.flatMap(qrParser.parse)
        let parsedText = fallbackReceiptText.flatMap(textParser.parse)

        if let parsedQR, let parsedText {
            return merge(qr: parsedQR, text: parsedText)
        }

        if let parsedQR {
            return parsedQR
        }

        if let parsedText {
            return parsedText
        }

        return nil
    }

    func parseReceiptText(_ text: String) -> ParsedReceipt? {
        textParser.parse(text)
    }

    func parseScannedPayload(_ payload: String) -> ParsedReceipt? {
        parse(qrPayload: payload, fallbackReceiptText: payload)
    }

    func parseWithRemoteDetails(
        qrPayload: String?,
        fallbackReceiptText: String? = nil
    ) async -> ParsedReceipt? {
        let outcome = await parseWithRemoteDetailsOutcome(
            qrPayload: qrPayload,
            fallbackReceiptText: fallbackReceiptText
        )
        return outcome.parsed
    }

    func parseWithRemoteDetailsOutcome(
        qrPayload: String?,
        fallbackReceiptText: String? = nil
    ) async -> ReceiptParsingWithRemoteOutcome {
        let localParsed = parse(qrPayload: qrPayload, fallbackReceiptText: fallbackReceiptText)
        guard let detailsRepository else {
            return ReceiptParsingWithRemoteOutcome(parsed: localParsed, warning: nil)
        }
        guard let qrPayload, let parsedQR = qrParser.parse(qrPayload) else {
            return ReceiptParsingWithRemoteOutcome(parsed: localParsed, warning: nil)
        }

        do {
            guard let remoteParsed = try await detailsRepository.fetchDetails(for: parsedQR) else {
                return ReceiptParsingWithRemoteOutcome(parsed: localParsed, warning: nil)
            }
            return ReceiptParsingWithRemoteOutcome(
                parsed: mergeRemote(remote: remoteParsed, fallback: localParsed),
                warning: nil
            )
        } catch let error as ReceiptDetailsFetchError {
            return ReceiptParsingWithRemoteOutcome(
                parsed: localParsed,
                warning: RemoteReceiptParsingWarning(reason: error.reason)
            )
        } catch {
            return ReceiptParsingWithRemoteOutcome(parsed: localParsed, warning: nil)
        }
    }

    func parseScannedPayloadWithRemoteDetails(_ payload: String) async -> ParsedReceipt? {
        await parseWithRemoteDetails(qrPayload: payload, fallbackReceiptText: payload)
    }

    func parseScannedPayloadWithRemoteDetailsOutcome(_ payload: String) async -> ReceiptParsingWithRemoteOutcome {
        await parseWithRemoteDetailsOutcome(qrPayload: payload, fallbackReceiptText: payload)
    }

    private func merge(qr: ParsedReceipt, text: ParsedReceipt) -> ParsedReceipt {
        ParsedReceipt(
            source: .qr,
            rawPayload: qr.rawPayload,
            purchaseDate: qr.purchaseDate ?? text.purchaseDate,
            totalAmount: qr.totalAmount ?? text.totalAmount,
            vatTotalAmount: text.vatTotalAmount,
            merchantName: text.merchantName,
            purchasePlace: text.purchasePlace,
            merchantAddress: text.merchantAddress,
            fiscalNumber: qr.fiscalNumber,
            fiscalDocumentNumber: qr.fiscalDocumentNumber,
            fiscalSign: qr.fiscalSign,
            operationType: qr.operationType,
            items: text.items
        )
    }

    private func mergeRemote(remote: ParsedReceipt, fallback: ParsedReceipt?) -> ParsedReceipt {
        guard let fallback else { return remote }
        let source: ReceiptSource = (remote.source == .qr || fallback.source == .qr) ? .qr : .text

        return ParsedReceipt(
            source: source,
            rawPayload: remote.rawPayload.isEmpty ? fallback.rawPayload : remote.rawPayload,
            purchaseDate: remote.purchaseDate ?? fallback.purchaseDate,
            totalAmount: remote.totalAmount ?? fallback.totalAmount,
            vatTotalAmount: remote.vatTotalAmount ?? fallback.vatTotalAmount,
            merchantName: remote.merchantName ?? fallback.merchantName,
            purchasePlace: remote.purchasePlace ?? fallback.purchasePlace,
            merchantAddress: remote.merchantAddress ?? fallback.merchantAddress,
            fiscalNumber: remote.fiscalNumber ?? fallback.fiscalNumber,
            fiscalDocumentNumber: remote.fiscalDocumentNumber ?? fallback.fiscalDocumentNumber,
            fiscalSign: remote.fiscalSign ?? fallback.fiscalSign,
            operationType: remote.operationType ?? fallback.operationType,
            items: remote.items.isEmpty ? fallback.items : remote.items
        )
    }
}
