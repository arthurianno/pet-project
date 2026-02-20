import Foundation
import Combine
import SwiftUI

@MainActor
final class HomeCrisisPlannerSheetViewModel: ObservableObject {
    struct Card: Identifiable {
        let mode: HomeCrisisMode
        let title: String
        let dailyLimitText: String
        let subtitle: String
        let strictDetailsText: String?
        let reserveText: String?
        let isSelected: Bool

        var id: String {
            mode.rawValue
        }
    }

    @Published private(set) var selectedMode: HomeCrisisMode

    let subtitle: LocalizedStringKey = "Choose how to recover your overspend"
    let navigationTitle: LocalizedStringKey = "Anti-crisis"
    let closeButtonTitle: LocalizedStringKey = "Close"
    let applyButtonTitle: LocalizedStringKey = "Apply"
    let disableButtonTitle: LocalizedStringKey = "Disable anti-crisis mode"

    private let scenarios: [HomeCrisisScenario]
    private let activePlan: HomeCrisisPlan?
    private let currencyCode: String

    init(
        scenarios: [HomeCrisisScenario],
        activePlan: HomeCrisisPlan?,
        currencyCode: String
    ) {
        self.scenarios = scenarios
        self.activePlan = activePlan
        self.currencyCode = currencyCode
        self.selectedMode = activePlan?.mode ?? scenarios.first?.mode ?? .soft
    }

    var cards: [Card] {
        scenarios.map { scenario in
            let strictDetailsText: String?
            if scenario.mode == .strict,
               let strictWindowDays = scenario.strictWindowDays,
               let followupDailyLimit = scenario.followupDailyLimit {
                strictDetailsText = String.localizedStringWithFormat(
                    String(localized: "After %lld days: %@ / day"),
                    strictWindowDays,
                    CurrencyFormatterService.string(from: followupDailyLimit, code: currencyCode)
                )
            } else {
                strictDetailsText = nil
            }

            let reserveText: String?
            if scenario.mode == .combo {
                reserveText = String.localizedStringWithFormat(
                    String(localized: "Reserve target: %@"),
                    CurrencyFormatterService.string(from: scenario.reserveAmount, code: currencyCode)
                )
            } else {
                reserveText = nil
            }

            return Card(
                mode: scenario.mode,
                title: scenario.mode.title,
                dailyLimitText: CurrencyFormatterService.string(from: scenario.dailyLimit, code: currencyCode),
                subtitle: scenario.mode.subtitle,
                strictDetailsText: strictDetailsText,
                reserveText: reserveText,
                isSelected: selectedMode == scenario.mode
            )
        }
    }

    var isApplyEnabled: Bool {
        selectedScenario != nil
    }

    var shouldShowDisableButton: Bool {
        activePlan != nil
    }

    func select(_ mode: HomeCrisisMode) {
        selectedMode = mode
    }

    func selectedScenarioForApply() -> HomeCrisisScenario? {
        selectedScenario
    }

    private var selectedScenario: HomeCrisisScenario? {
        scenarios.first(where: { $0.mode == selectedMode })
    }
}
