import Foundation
import Testing
@testable import Family_Helper

struct ReceiptParsingTests {
    private var parser: ReceiptParsingUseCase {
        ReceiptParsingUseCase()
    }

    @Test
    func parsesStandardFnSQrPayload() {
        let payload = "t=20260212T1143&s=202.00&fn=7380440902515305&i=10542&fp=2251247753&n=1"

        let parsed = parser.parse(qrPayload: payload)

        #expect(parsed?.source == .qr)
        #expect(parsed?.totalAmount == 202.00)
        #expect(parsed?.fiscalNumber == "7380440902515305")
        #expect(parsed?.fiscalDocumentNumber == "10542")
        #expect(parsed?.fiscalSign == "2251247753")
        #expect(parsed?.operationType == 1)
        #expect(parsed?.items.isEmpty == true)
    }

    @Test
    func parsesQrPayloadInsideUrl() {
        let payload = "https://example.com/check?t=20260212T1143&s=202.00&fn=7380440902515305&i=10542&fp=2251247753&n=1"

        let parsed = parser.parse(qrPayload: payload)

        #expect(parsed?.source == .qr)
        #expect(parsed?.totalAmount == 202.00)
        #expect(parsed?.fiscalDocumentNumber == "10542")
    }

    @Test
    func fallsBackToTextParsingWhenQrIsMissing() {
        let text = """
        Кассовый чек
        ООО Ромашка
        Адрес: г. Москва, ул. Тверская, д. 1
        Молоко 89.90
        Хлеб 45.10
        НДС 20% 22.50
        ИТОГО 135.00
        12.02.2026 11:43
        """

        let parsed = parser.parse(qrPayload: nil, fallbackReceiptText: text)

        #expect(parsed?.source == .text)
        #expect(parsed?.merchantName == "ООО Ромашка")
        #expect(parsed?.merchantAddress == "г. Москва, ул. Тверская, д. 1")
        #expect(parsed?.totalAmount == 135.00)
        #expect(parsed?.vatTotalAmount == 22.50)
        #expect(parsed?.items.count == 2)
        #expect(parsed?.items.first?.name == "Молоко")
        #expect(parsed?.items.first?.amount == 89.90)
    }

    @Test
    func prefersQrWhenBothQrAndTextArePresent() {
        let qr = "t=20260212T1143&s=202.00&fn=7380440902515305&i=10542&fp=2251247753&n=1"
        let text = """
        АКЦИОНЕРНОЕ ОБЩЕСТВО "ВКУСВИЛЛ"
        Адрес: г. Москва, Зеленоград
        1\t[M] Сыр "Чечил", 100 г,шт\t202.00\t1\t202.00
        Место расчета: Магазин продуктов для здорового питания
        НДС итога чека со ставкой 10%\t\t18.36
        ИТОГО:\t\t202.00
        """

        let parsed = parser.parse(qrPayload: qr, fallbackReceiptText: text)

        #expect(parsed?.source == .qr)
        #expect(parsed?.totalAmount == 202.00)
        #expect(parsed?.merchantName == "АКЦИОНЕРНОЕ ОБЩЕСТВО \"ВКУСВИЛЛ\"")
        #expect(parsed?.merchantAddress == "г. Москва, Зеленоград")
        #expect(parsed?.purchasePlace == "Магазин продуктов для здорового питания")
        #expect(parsed?.vatTotalAmount == 18.36)
        #expect(parsed?.items.count == 1)
        #expect(parsed?.items.first?.name == "[M] Сыр \"Чечил\", 100 г,шт")
        #expect(parsed?.items.first?.amount == 202.00)
    }

    @Test
    func parsesRawPayloadWithAutoFallback() {
        let payload = """
        ООО Ромашка
        Адрес: г. Казань, ул. Баумана, д. 2
        Кефир 99.00
        ИТОГ 99.00
        """

        let parsed = parser.parseScannedPayload(payload)

        #expect(parsed?.source == .text)
        #expect(parsed?.totalAmount == 99.00)
        #expect(parsed?.merchantAddress == "г. Казань, ул. Баумана, д. 2")
    }

    @Test
    func mergesRemoteReceiptDetailsWhenApiReturnsData() async {
        let qr = "t=20260212T1143&s=202.00&fn=7380440902515305&i=10542&fp=2251247753&n=1"
        let remote = ParsedReceipt(
            source: .qr,
            rawPayload: qr,
            purchaseDate: nil,
            totalAmount: 202.00,
            vatTotalAmount: 18.36,
            merchantName: "АКЦИОНЕРНОЕ ОБЩЕСТВО \"ВКУСВИЛЛ\"",
            purchasePlace: "Магазин продуктов для здорового питания",
            merchantAddress: "г. Москва, Зеленоград",
            fiscalNumber: "7380440902515305",
            fiscalDocumentNumber: "10542",
            fiscalSign: "2251247753",
            operationType: 1,
            items: [
                ReceiptItem(name: "[M] Сыр \"Чечил\", 100 г,шт", amount: 202.00, vatAmount: nil)
            ]
        )
        let useCase = ReceiptParsingUseCase(
            detailsRepository: StubReceiptDetailsRepository(result: remote)
        )

        let parsed = await useCase.parseWithRemoteDetails(qrPayload: qr, fallbackReceiptText: nil)

        #expect(parsed?.source == .qr)
        #expect(parsed?.merchantName == "АКЦИОНЕРНОЕ ОБЩЕСТВО \"ВКУСВИЛЛ\"")
        #expect(parsed?.purchasePlace == "Магазин продуктов для здорового питания")
        #expect(parsed?.merchantAddress == "г. Москва, Зеленоград")
        #expect(parsed?.vatTotalAmount == 18.36)
        #expect(parsed?.items.count == 1)
        #expect(parsed?.items.first?.amount == 202.00)
    }

    @Test
    func returnsWarningWhenRemoteLookupBlockedByGuard() async {
        let qr = "t=20260212T1143&s=202.00&fn=7380440902515305&i=10542&fp=2251247753&n=1"
        let useCase = ReceiptParsingUseCase(
            detailsRepository: StubFailingReceiptDetailsRepository(
                error: ReceiptDetailsFetchError.blocked(
                    reason: .vpnTunnel(interface: "utun7"),
                    endpoint: URL(string: "https://proverkacheka.com/api/v1/check/get")!
                )
            )
        )

        let outcome = await useCase.parseScannedPayloadWithRemoteDetailsOutcome(qr)

        #expect(outcome.parsed?.source == .qr)
        #expect(outcome.warning?.reason == .vpnTunnel(interface: "utun7"))
    }
}

private struct StubReceiptDetailsRepository: ReceiptDetailsRepository {
    let result: ParsedReceipt?

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        result
    }
}

private struct StubFailingReceiptDetailsRepository: ReceiptDetailsRepository {
    let error: Error

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        throw error
    }
}
