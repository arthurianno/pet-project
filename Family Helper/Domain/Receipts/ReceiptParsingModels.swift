import Foundation

enum ReceiptSource: Equatable {
    case qr
    case text
}

struct ReceiptItem: Equatable {
    let name: String
    let amount: Double
    let vatAmount: Double?
}

struct ParsedReceipt: Equatable {
    let source: ReceiptSource
    let rawPayload: String
    let purchaseDate: Date?
    let totalAmount: Double?
    let vatTotalAmount: Double?
    let merchantName: String?
    let purchasePlace: String?
    let merchantAddress: String?
    let fiscalNumber: String?
    let fiscalDocumentNumber: String?
    let fiscalSign: String?
    let operationType: Int?
    let items: [ReceiptItem]
}
