import SwiftUI

struct SettingsThemeCard: View {
    @Environment(\.colorScheme) private var colorScheme

    @Binding var selectedTheme: SettingsTheme

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Label("Внешний вид", systemImage: "paintbrush.pointed")
                .font(.headline)

            Picker("Тема приложения", selection: $selectedTheme) {
                ForEach(SettingsTheme.allCases) { theme in
                    Text(theme.rawValue).tag(theme)
                }
            }
            .pickerStyle(.segmented)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
        .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
    }
}

struct SettingsFinanceCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let budgetTitle: String
    let budgetValue: String
    let onTapBudget: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Label("Мои финансы", systemImage: "creditcard")
                .font(.headline)

            Button(action: onTapBudget) {
                HStack(spacing: DS.Spacing.sm) {
                    Text(budgetTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Spacer()

                    Text(budgetValue)
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)

                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(DS.Spacing.md)
                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous)
                .strokeBorder(.primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)), lineWidth: 1)
        )
        .shadow(color: DSSurface.cardShadowColor(for: colorScheme), radius: DS.Shadow.cardRadius, x: 0, y: DS.Shadow.cardY)
    }
}
