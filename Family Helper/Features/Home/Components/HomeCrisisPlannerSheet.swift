import SwiftUI

struct HomeCrisisPlannerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let scenarios: [HomeCrisisScenario]
    let activePlan: HomeCrisisPlan?
    let currencyCode: String
    let onApply: (HomeCrisisScenario) -> Void
    let onDisable: () -> Void

    @State private var selectedMode: HomeCrisisMode

    init(
        scenarios: [HomeCrisisScenario],
        activePlan: HomeCrisisPlan?,
        currencyCode: String,
        onApply: @escaping (HomeCrisisScenario) -> Void,
        onDisable: @escaping () -> Void
    ) {
        self.scenarios = scenarios
        self.activePlan = activePlan
        self.currencyCode = currencyCode
        self.onApply = onApply
        self.onDisable = onDisable

        let initialMode = activePlan?.mode ?? scenarios.first?.mode ?? .soft
        _selectedMode = State(initialValue: initialMode)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: DS.Spacing.md) {
                    Text("Choose how to recover your overspend")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(scenarios) { scenario in
                        scenarioCard(scenario)
                    }
                }
                .padding(.horizontal, DS.Spacing.section)
                .padding(.top, DS.Spacing.section)
                .padding(.bottom, DS.Spacing.lg)
            }
            .navigationTitle("Anti-crisis")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        applySelectedScenario()
                    }
                    .disabled(selectedScenario == nil)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if activePlan != nil {
                    Button(role: .destructive) {
                        onDisable()
                        dismiss()
                    } label: {
                        Text("Disable anti-crisis mode")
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

    private var selectedScenario: HomeCrisisScenario? {
        scenarios.first(where: { $0.mode == selectedMode })
    }

    private func applySelectedScenario() {
        guard let selectedScenario else { return }
        onApply(selectedScenario)
        dismiss()
    }

    private func scenarioCard(_ scenario: HomeCrisisScenario) -> some View {
        Button {
            selectedMode = scenario.mode
        } label: {
            VStack(alignment: .leading, spacing: DS.Spacing.sm) {
                HStack {
                    Text(scenario.mode.title)
                        .font(.headline)
                    Spacer()
                    Text(CurrencyFormatterService.string(from: scenario.dailyLimit, code: currencyCode))
                        .font(.headline)
                }

                Text(scenario.mode.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)

                if scenario.mode == .strict,
                   let strictWindowDays = scenario.strictWindowDays,
                   let followupDailyLimit = scenario.followupDailyLimit {
                    Text("After \(strictWindowDays) days: \(CurrencyFormatterService.string(from: followupDailyLimit, code: currencyCode)) / day")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if scenario.mode == .combo {
                    Text("Reserve target: \(CurrencyFormatterService.string(from: scenario.reserveAmount, code: currencyCode))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .fill(Color.accentColor.opacity(selectedMode == scenario.mode ? 0.14 : 0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous)
                    .stroke(
                        selectedMode == scenario.mode ? Color.accentColor.opacity(0.7) : Color.primary.opacity(0.08),
                        lineWidth: selectedMode == scenario.mode ? 1.5 : 1
                    )
            )
            .contentShape(RoundedRectangle(cornerRadius: DS.Radius.md, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
