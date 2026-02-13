import Foundation

enum ScannerSheetState: Equatable {
    case scanning
    case success
    case failure(String)

    var title: String {
        switch self {
        case .scanning: return "Scanning..."
        case .success: return "QR detected"
        case .failure: return "Camera error"
        }
    }

    var message: String {
        switch self {
        case .scanning:
            return "Point QR code inside the frame"
        case .success:
            return "QR captured"
        case .failure(let details):
            return details
        }
    }
}
