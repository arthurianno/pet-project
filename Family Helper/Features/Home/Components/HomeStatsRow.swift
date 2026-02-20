import SwiftUI

struct HomeStatsRow: View {
    let viewModel: HomeStatsRowViewModel

    var body: some View {
        HStack(spacing: DS.Spacing.md) {
            ForEach(viewModel.items) { item in
                HomeStatCard(item: item)
            }
        }
    }
}

private struct HomeStatCard: View {
    let item: HomeStatsRowViewModel.Item

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.sm) {
            Label(item.titleKey, systemImage: item.systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(item.tint)

            Text(item.amountText)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .animation(DS.Motion.valueChange, value: item.amount)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(DS.Spacing.lg)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
