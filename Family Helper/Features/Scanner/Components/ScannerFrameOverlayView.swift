import SwiftUI

struct ScannerFrameOverlayView: View {
    var body: some View {
        GeometryReader { geo in
            let width = max(0, geo.size.width - DS.Size.scannerOverlayInset * 2)
            let frameHeight = width * DS.Size.scannerGuideHeightRatio

            RoundedRectangle(cornerRadius: DS.Size.scannerGuideCornerRadius, style: .continuous)
                .strokeBorder(Color.white.opacity(0.95), style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                .frame(width: width, height: frameHeight)
                .shadow(color: .black.opacity(0.35), radius: 8, x: 0, y: 2)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)
        }
        .allowsHitTesting(false)
    }
}
