import SwiftUI

struct ScannerStatusChipView: View {
    let title: LocalizedStringKey
    let backgroundColor: Color
    let foregroundColor: Color

    var body: some View {
        Text(title)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.xs)
            .background(backgroundColor, in: Capsule())
            .foregroundStyle(foregroundColor)
    }
}
