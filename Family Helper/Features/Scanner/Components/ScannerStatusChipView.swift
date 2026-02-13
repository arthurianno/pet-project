import SwiftUI

struct ScannerStatusChipView: View {
    let state: ScannerSheetState

    var body: some View {
        Text(LocalizedStringKey(state.title))
            .font(.caption.weight(.semibold))
            .padding(.horizontal, DS.Spacing.md)
            .padding(.vertical, DS.Spacing.xs)
            .background(backgroundColor, in: Capsule())
            .foregroundStyle(foregroundColor)
    }

    private var backgroundColor: Color {
        switch state {
        case .scanning: return .blue.opacity(0.16)
        case .success: return .green.opacity(0.18)
        case .failure: return .red.opacity(0.18)
        }
    }

    private var foregroundColor: Color {
        switch state {
        case .scanning: return .blue
        case .success: return .green
        case .failure: return .red
        }
    }
}
