import Foundation
import Testing
@testable import Family_Helper

struct ReceiptCategoryClassifierTests {
    private let classifier = ReceiptCategoryClassifier()

    @Test
    func mapsAuchanMerchantToGroceries() {
        let receipt = makeReceipt(
            merchant: "ООО АШАН",
            place: "Ашан Марьина Роща",
            items: [ReceiptItem(name: "Сыр", amount: 202, vatAmount: nil)]
        )

        let category = classifier.classify(receipt)

        #expect(category == .groceries)
    }

    @Test
    func mapsFuelStationToTransport() {
        let receipt = makeReceipt(
            merchant: "АЗС Лукойл",
            place: "АЗС 123",
            items: [ReceiptItem(name: "Бензин АИ-95", amount: 3200, vatAmount: nil)]
        )

        let category = classifier.classify(receipt)

        #expect(category == .transport)
    }

    @Test
    func mapsCoffeeShopToDining() {
        let receipt = makeReceipt(
            merchant: "Coffee Point",
            place: "Кафе у офиса",
            items: [ReceiptItem(name: "Капучино", amount: 250, vatAmount: nil)]
        )

        let category = classifier.classify(receipt)

        #expect(category == .dining)
    }

    @Test
    func mapsUnknownReceiptToOther() {
        let receipt = makeReceipt(
            merchant: "ООО ТехСервис",
            place: "Сервисный центр",
            items: [ReceiptItem(name: "Услуга", amount: 1500, vatAmount: nil)]
        )

        let category = classifier.classify(receipt)

        #expect(category == .other)
    }

    private func makeReceipt(
        merchant: String?,
        place: String?,
        items: [ReceiptItem]
    ) -> ParsedReceipt {
        ParsedReceipt(
            source: .qr,
            rawPayload: "t=20260213T1200&s=100.00&fn=1&i=1&fp=1&n=1",
            purchaseDate: nil,
            totalAmount: 100,
            vatTotalAmount: nil,
            merchantName: merchant,
            purchasePlace: place,
            merchantAddress: nil,
            fiscalNumber: "1",
            fiscalDocumentNumber: "1",
            fiscalSign: "1",
            operationType: 1,
            items: items
        )
    }
}
