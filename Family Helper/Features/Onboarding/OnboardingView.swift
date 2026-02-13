//
//  OnboardingView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import Foundation
import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settings: [BudgetSettings]
    @AppStorage(AppFlowState.forceOnboardingKey) private var forceOnboarding = false

    @State private var budgetText: String = ""

    private let quickBudgetPresets = [500, 1000, 2000, 3000]

    private var container: AppContainer {
        AppContainer(modelContext: modelContext)
    }

    private var parsedBudget: Double? {
        let cleaned = budgetText.replacingOccurrences(of: ",", with: ".")
        return Double(cleaned)
    }

    private var currencyCode: String {
        settings.first?.currencyCode ?? (Locale.current.currency?.identifier ?? "EUR")
    }

    private var suggestedDailyBudget: Double {
        guard let parsedBudget else { return 0 }
        return parsedBudget / 30
    }

    var body: some View {
        let existingSettings = settings.first

        NavigationStack {
            ZStack {
                OnboardingBackgroundView()

                VStack(spacing: DS.Spacing.xxl) {
                    OnboardingHeroSection()

                    OnboardingBudgetCard(
                        currencyCode: currencyCode,
                        quickBudgetPresets: quickBudgetPresets,
                        parsedBudget: parsedBudget,
                        suggestedDailyBudget: suggestedDailyBudget,
                        budgetText: $budgetText
                    )

                    OnboardingContinueButton(isEnabled: (parsedBudget ?? 0) > 0) {
                        saveBudgetAndContinue()
                    }

                    if let existingSettings, existingSettings.monthlyBudget > 0 {
                        Button("Back to Home") {
                            forceOnboarding = false
                        }
                        .buttonStyle(.bordered)
                    }

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, DS.Spacing.section)
                .padding(.vertical, DS.Spacing.lg)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            if budgetText.isEmpty, let settings = settings.first {
                budgetText = settings.monthlyBudget > 0 ? String(format: "%.0f", settings.monthlyBudget) : ""
            }
        }
        .animation(DS.Motion.entrance, value: (parsedBudget ?? 0) > 0)
    }

    private func saveBudgetAndContinue() {
        guard let parsedBudget, parsedBudget > 0 else { return }
        container.budgetUseCases.saveMonthlyBudget(parsedBudget)
        forceOnboarding = false
    }
}

#Preview {
    OnboardingView()
}
