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
        .cardStyle()
    }
}

struct NotificationsCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @Binding var isNotificationsEnabled: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Label("Уведомления", systemImage: "bell")
                .font(.headline)
            VStack(alignment: .leading, spacing: DS.Spacing.md) {
                Toggle("Уведомления кастом 1", isOn: $isNotificationsEnabled)
                    .cardStyle()
                Toggle("Уведомления кастом 2", isOn: $isNotificationsEnabled)
                    .cardStyle()
                Toggle("Уведомления кастом 3", isOn: $isNotificationsEnabled)
                    .cardStyle()
                Toggle("Уведомления кастом 4", isOn: $isNotificationsEnabled)
                    .cardStyle()
            }
            
        }
        .cardStyle()
    }
}

struct ResetOnboardingCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let onReset: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Button(action: onReset){
                Text("Начать заново")
                    .frame(maxWidth: .infinity)
            }
        }
        .cardStyle()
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
        .cardStyle()
    }
}
