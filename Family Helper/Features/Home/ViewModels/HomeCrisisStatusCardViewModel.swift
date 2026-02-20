import Foundation
import SwiftUI

struct HomeCrisisStatusCardViewModel {
    enum Content {
        case hidden
        case onboarding(Onboarding)
        case active(Active)
    }

    struct Onboarding {
        let title: LocalizedStringKey = "Anti-crisis mode"
        let message: String
        let buttonTitle: LocalizedStringKey = "Choose scenario"
    }

    struct Active {
        let title: LocalizedStringKey = "Anti-crisis active"
        let modeTitle: String
        let currentDailyLimitText: String
        let strictDetailsText: String?
        let showAdjustButton: Bool
        let adjustButtonTitle: LocalizedStringKey = "Adjust"
        let disableButtonTitle: LocalizedStringKey = "Disable"
    }

    let content: Content

    init(
        activePlan: HomeCrisisPlan?,
        isOverDaily: Bool,
        deficit: Double,
        currentDailyLimit: Double,
        currencyCode: String,
        canOpenPlanner: Bool
    ) {
        if let activePlan {
            let strictDetailsText: String?
            if activePlan.mode == .strict,
               let strictWindowDays = activePlan.strictWindowDays,
               let followupDailyLimit = activePlan.followupDailyLimit {
                strictDetailsText = String.localizedStringWithFormat(
                    String(localized: "After %lld days: %@ / day"),
                    strictWindowDays,
                    CurrencyFormatterService.string(from: followupDailyLimit, code: currencyCode)
                )
            } else {
                strictDetailsText = nil
            }

            self.content = .active(
                Active(
                    modeTitle: activePlan.mode.title,
                    currentDailyLimitText: String.localizedStringWithFormat(
                        String(localized: "Current daily limit: %@"),
                        CurrencyFormatterService.string(from: currentDailyLimit, code: currencyCode)
                    ),
                    strictDetailsText: strictDetailsText,
                    showAdjustButton: canOpenPlanner
                )
            )
            return
        }

        if isOverDaily {
            self.content = .onboarding(
                Onboarding(
                    message: String.localizedStringWithFormat(
                        String(localized: "You are over today's limit by %@. Pick an automatic recovery scenario."),
                        CurrencyFormatterService.string(from: deficit, code: currencyCode)
                    )
                )
            )
            return
        }

        self.content = .hidden
    }

    var isVisible: Bool {
        switch content {
        case .hidden:
            return false
        case .onboarding, .active:
            return true
        }
    }
}
