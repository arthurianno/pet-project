import Foundation

protocol ReceiptDetailsRepository {
    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt?
}
