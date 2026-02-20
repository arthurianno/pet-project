import SwiftUI

struct ScannerHeaderView: View {
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top) {
            HStack(spacing: DS.Spacing.sm) {
                Image(systemName: "qrcode.viewfinder")
                    .font(.system(size: DS.Size.scannerHeaderIcon, weight: .semibold))
                    .foregroundStyle(Color.accentColor)

                VStack(alignment: .leading, spacing: DS.Spacing.xxs) {
                    Text(title)
                        .font(.headline)
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .bold))
                    .padding(DS.Spacing.md)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .buttonStyle(.plain)
        }
    }
}
