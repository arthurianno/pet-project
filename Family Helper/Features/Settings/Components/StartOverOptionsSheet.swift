import SwiftUI

struct StartOverOptionsSheet: View {
    @Environment(\.colorScheme) private var colorScheme

    let onReconfigureBudget: () -> Void
    let onCleanMonth: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color(uiColor: .systemGroupedBackground)
                .ignoresSafeArea()

            LinearGradient(
                colors: [
                    Color.accentColor.opacity(colorScheme == .dark ? 0.2 : 0.1),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(alignment: .leading, spacing: DS.Spacing.lg) {
                header

                optionButton(
                    title: "Перенастроить бюджет",
                    subtitle: "Сбросит сумму бюджета и откроет onboarding заново.",
                    badge: "Расходы сохранятся",
                    symbol: "slider.horizontal.3",
                    accent: .accentColor,
                    action: onReconfigureBudget
                )

                optionButton(
                    title: "Начать чистый месяц",
                    subtitle: "Сбросит бюджет, удалит расходы текущего месяца и запустит onboarding.",
                    badge: "Удалит расходы за текущий месяц",
                    symbol: "sparkles",
                    accent: .red,
                    action: onCleanMonth
                )

                Button("Отмена", action: onCancel)
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, DS.Spacing.md)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                            .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                    )
            }
            .padding(DS.Spacing.section)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: DS.Spacing.md) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.accentColor,
                                Color.cyan
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 42, height: 42)

                Image(systemName: "arrow.counterclockwise")
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: DS.Spacing.xs) {
                Text("Как начать заново?")
                    .font(.headline)

                Text("Выберите вариант. Действие нельзя отменить.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func optionButton(
        title: String,
        subtitle: String,
        badge: String,
        symbol: String,
        accent: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                HStack(spacing: DS.Spacing.sm) {
                    ZStack {
                        Circle()
                            .fill(accent.opacity(0.14))
                            .frame(width: 30, height: 30)

                        Image(systemName: symbol)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(accent)
                    }

                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.tertiary)
                }

                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                Text(badge)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(accent)
                    .padding(.horizontal, DS.Spacing.sm)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(accent.opacity(0.14), in: Capsule())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(DS.Spacing.lg)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .strokeBorder(
                        .primary.opacity(DSSurface.cardStrokeOpacity(for: colorScheme)),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
