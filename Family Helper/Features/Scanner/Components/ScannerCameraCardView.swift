import SwiftUI

struct ScannerCameraCardView: View {
    let refreshID: UUID
    let onResult: (String) -> Void
    let onError: (Error) -> Void

    var body: some View {
        ZStack {
            QrScannerView(onResult: onResult, onError: onError)
                .id(refreshID)

            //ScannerFrameOverlayView()

            LinearGradient(
                colors: [.black.opacity(0.35), .clear, .black.opacity(0.45)],
                startPoint: .top,
                endPoint: .bottom
            )
            .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: DS.Size.scannerCornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Size.scannerCornerRadius, style: .continuous)
                .strokeBorder(.white.opacity(0.25), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.22), radius: DS.Shadow.scannerRadius, x: 0, y: DS.Shadow.scannerY)
    }
}
