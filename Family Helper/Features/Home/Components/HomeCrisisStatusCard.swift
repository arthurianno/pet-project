import SwiftUI

struct HomeCrisisStatusCard: View {
    let activePlan: HomeCrisisPlan?
    let isOverDaily: Bool
    let deficit: Double
    let currentDailyLimit: Double
    let currencyCode: String
    let canOpenPlanner: Bool
    let onOpenPlanner: () -> Void
    let onDisablePlan: () -> Void

    var body: some View {
        if let activePlan {
            activePlanCard(activePlan)
        } else if isOverDaily {
            onboardingCard
        }
    }

    @ViewBuilder
    private var onboardingCard: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text("Anti-crisis mode")
                .font(.headline)

            Text("You are over today's limit by \(CurrencyFormatterService.string(from: deficit, code: currencyCode)). Pick an automatic recovery scenario.")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button(action: onOpenPlanner) {
                Label("Choose scenario", systemImage: "bolt.shield")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private func activePlanCard(_ plan: HomeCrisisPlan) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Label("Anti-crisis active", systemImage: "checkmark.shield")
                    .font(.headline)

                Spacer()

                Text(plan.mode.title)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(Color.accentColor.opacity(0.16), in: Capsule())
            }

            Text("Current daily limit: \(CurrencyFormatterService.string(from: currentDailyLimit, code: currencyCode))")
                .font(.subheadline)

            if plan.mode == .strict,
               let strictWindowDays = plan.strictWindowDays,
               let followupDailyLimit = plan.followupDailyLimit {
                Text("After \(strictWindowDays) days: \(CurrencyFormatterService.string(from: followupDailyLimit, code: currencyCode)) / day")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: DS.Spacing.md) {
                if canOpenPlanner {
                    Button(action: onOpenPlanner) {
                        Text("Adjust")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button(role: .destructive, action: onDisablePlan) {
                    Text("Disable")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }
}
