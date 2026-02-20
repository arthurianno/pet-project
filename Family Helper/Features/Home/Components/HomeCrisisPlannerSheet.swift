import SwiftUI

struct HomeCrisisPlannerSheet: View {
    @Environment(\.dismiss) private var dismiss

    @StateObject private var viewModel: HomeCrisisPlannerSheetViewModel
    let onApply: (HomeCrisisScenario) -> Void
    let onDisable: () -> Void

    init(
        scenarios: [HomeCrisisScenario],
        activePlan: HomeCrisisPlan?,
        currencyCode: String,
        onApply: @escaping (HomeCrisisScenario) -> Void,
        onDisable: @escaping () -> Void
    ) {
        self.onApply = onApply
        self.onDisable = onDisable
        _viewModel = StateObject(
            wrappedValue: HomeCrisisPlannerSheetViewModel(
                scenarios: scenarios,
                activePlan: activePlan,
                currencyCode: currencyCode
            )
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.md) {
                    Text(viewModel.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(viewModel.cards) { card in
                        scenarioCard(card)
                    }
                }
                .padding(.horizontal, DS.Spacing.section)
                .padding(.top, DS.Spacing.section)
                .padding(.bottom, DS.Spacing.lg)
            }
            .navigationTitle(viewModel.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(viewModel.closeButtonTitle) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(viewModel.applyButtonTitle) {
                        applySelectedScenario()
                    }
                    .disabled(!viewModel.isApplyEnabled)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if viewModel.shouldShowDisableButton {
                    Button(role: .destructive) {
                        onDisable()
                        dismiss()
                    } label: {
                        Text(viewModel.disableButtonTitle)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .padding(.horizontal, DS.Spacing.section)
                    .padding(.vertical, DS.Spacing.sm)
                    .background(.ultraThinMaterial)
                }
            }
        }
    }

    private func applySelectedScenario() {
        guard let selectedScenario = viewModel.selectedScenarioForApply() else { return }
        onApply(selectedScenario)
        dismiss()
    }

    private func scenarioCard(_ card: HomeCrisisPlannerSheetViewModel.Card) -> some View {
        Button {
            viewModel.select(card.mode)
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                HStack {
                    Text(card.title)
                        .font(.headline)
                    Spacer()
                    Text(card.dailyLimitText)
                        .font(.headline)
                }

                Text(card.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                if let strictDetailsText = card.strictDetailsText {
                    Text(strictDetailsText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let reserveText = card.reserveText {
                    Text(reserveText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .fill(Color.accentColor.opacity(card.isSelected ? 0.14 : 0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .stroke(
                        card.isSelected ? Color.accentColor.opacity(0.7) : Color.primary.opacity(0.08),
                        lineWidth: card.isSelected ? 1.5 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
