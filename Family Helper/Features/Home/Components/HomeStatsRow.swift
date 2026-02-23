import SwiftUI

struct HomeStatsRow: View {
    let viewModel: HomeStatsRowViewModel

    var body: some View {
        HStack(spacing: DS.Spacing.sm) {
            ForEach(viewModel.items) { item in
                HomeStatCard(item: item)
            }
        }
    }
}

private struct HomeStatCard: View {
    let item: HomeStatsRowViewModel.Item

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.xs) {
            HStack(spacing: DS.Spacing.xs) {
                Image(systemName: item.systemImage)
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(item.tint)
                    .frame(width: 18, height: 18)
                    .background(item.tint.opacity(0.14), in: Circle())

                Text(item.titleKey)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(item.tint)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }

            Text(item.amountText)
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.62)
                .animation(DS.Motion.valueChange, value: item.amount)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, DS.Spacing.md)
        .padding(.vertical, DS.Spacing.lg)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
    }
}
