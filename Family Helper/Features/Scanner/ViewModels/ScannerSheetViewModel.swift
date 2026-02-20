import Foundation
import Combine
import SwiftUI

@MainActor
final class ScannerSheetViewModel: ObservableObject {
    @Published private(set) var state: ScannerSheetState = .scanning
    @Published private(set) var refreshID = UUID()

    var statusTitle: LocalizedStringKey {
        LocalizedStringKey(state.title)
    }

    var statusBackgroundColor: Color {
        switch state {
        case .scanning:
            return .blue.opacity(0.16)
        case .success:
            return .green.opacity(0.18)
        case .failure:
            return .red.opacity(0.18)
        }
    }

    var statusForegroundColor: Color {
        switch state {
        case .scanning:
            return .blue
        case .success:
            return .green
        case .failure:
            return .red
        }
    }

    var headerTitle: LocalizedStringKey {
        "Scan receipt"
    }

    var headerMessage: LocalizedStringKey {
        LocalizedStringKey(state.message)
    }

    var shouldShowRetryButton: Bool {
        if case .failure = state {
            return true
        }
        return false
    }

    func capture(_ rawValue: String) -> String? {
        let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }
        state = .success
        return value
    }

    @discardableResult
    func handleCapturedValue(_ rawValue: String, onResult: (String) -> Void) -> Bool {
        guard let scannedValue = capture(rawValue) else { return false }
        onResult(scannedValue)
        return true
    }

    func fail(with error: Error) {
        state = .failure(error.localizedDescription)
    }

    func retry() {
        state = .scanning
        refreshID = UUID()
    }
}
