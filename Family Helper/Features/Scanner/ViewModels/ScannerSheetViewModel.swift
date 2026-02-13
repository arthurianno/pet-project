import Foundation
import Combine

@MainActor
final class ScannerSheetViewModel: ObservableObject {
    @Published private(set) var state: ScannerSheetState = .scanning
    @Published private(set) var refreshID = UUID()

    func capture(_ rawValue: String) -> String? {
        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }
        state = .success
        return value
    }

    func fail(with error: Error) {
        state = .failure(error.localizedDescription)
    }

    func retry() {
        state = .scanning
        refreshID = UUID()
    }
}
