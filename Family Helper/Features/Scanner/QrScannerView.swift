import SwiftUI
import UIKit

struct QrScannerView: UIViewControllerRepresentable {
    typealias UIViewControllerType = ScannerViewController

    let onResult: (String) -> Void
    let onError: (Error) -> Void

    func makeUIViewController(context: Context) -> ScannerViewController {
        let vc = ScannerViewController()
        vc.onResult = onResult
        vc.onError = onError
        return vc
    }

    func updateUIViewController(_ uiViewController: ScannerViewController, context: Context) {}
}
