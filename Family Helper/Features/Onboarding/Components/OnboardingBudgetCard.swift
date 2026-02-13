import SwiftUI

struct OnboardingBudgetCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let currencyCode: String
    let quickBudgetPresets: [Int]
    let parsedBudget: Double?
    let suggestedDailyBudget: Double

    @Binding var budgetText: String

    var body: some View {
        VStack(spacing: DS.Spacing.xl) {
            HStack {
                Text(currencyCode)
                    .font(.headline)
                    .foregroundStyle(.secondary)

                TextField("e.g. 2000", text: $budgetText)
                    .keyboardType(.decimalPad)
                    .font(.system(size: DS.Typography.inputAmount, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.trailing)
            }
            .padding(DS.Spacing.xxl)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))

            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                Text("Quick picks")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: DS.Spacing.sm), count: 4), spacing: DS.Spacing.sm) {
                    ForEach(quickBudgetPresets, id: \.self) { value in
                        Button {
                            budgetText = String(value)
                        } label: {
                            Text("\(value)")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, DS.Spacing.md)
                        }
                        .buttonStyle(.bordered)
                        .tint(.accentColor)
                    }
                }
            }

            if let parsedBudget, parsedBudget > 0 {
                VStack(spacing: DS.Spacing.xxs) {
                    Text("Today you can spend")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text(CurrencyFormatterService.string(from: suggestedDailyBudget, code: currencyCode))
                        .font(.system(size: DS.Typography.inputAmount, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Spacing.xl)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .padding(DS.Spacing.xxl)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.xl, style: .continuous)
                .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
        .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
    }
}
