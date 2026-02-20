import SwiftUI

struct HomeCrisisStatusCard: View {
    let viewModel: HomeCrisisStatusCardViewModel
    let onOpenPlanner: () -> Void
    let onDisablePlan: () -> Void

    var body: some View {
        switch viewModel.content {
        case .hidden:
            EmptyView()
        case let .onboarding(content):
            onboardingCard(content)
        case let .active(content):
            activePlanCard(content)
        }
    }

    private func onboardingCard(_ content: HomeCrisisStatusCardViewModel.Onboarding) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            Text(content.title)
                .font(.headline)

            Text(content.message)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Button(action: onOpenPlanner) {
                Label(content.buttonTitle, systemImage: "bolt.shield")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: DS.Radius.lg, style: .continuous))
    }

    private func activePlanCard(_ content: HomeCrisisStatusCardViewModel.Active) -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.md) {
            HStack {
                Label(content.title, systemImage: "checkmark.shield")
                    .font(.headline)

                Spacer()

                Text(content.modeTitle)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, DS.Spacing.md)
                    .padding(.vertical, DS.Spacing.xs)
                    .background(Color.accentColor.opacity(0.16), in: Capsule())
            }

            Text(content.currentDailyLimitText)
                .font(.subheadline)

            if let strictDetailsText = content.strictDetailsText {
                Text(strictDetailsText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: DS.Spacing.md) {
                if content.showAdjustButton {
                    Button(action: onOpenPlanner) {
                        Text(content.adjustButtonTitle)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }

                Button(role: .destructive, action: onDisablePlan) {
                    Text(content.disableButtonTitle)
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
