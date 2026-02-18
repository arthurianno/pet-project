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
    @Environment(\.appDependencies) private var dependencies
    @Query private var settings: [BudgetSettings]

    @StateObject private var viewModel = OnboardingViewModel()

    var body: some View {
        ZStack {
            OnboardingBackgroundView()

            VStack(spacing: DS.Spacing.xxl) {
                OnboardingHeroSection()

                OnboardingBudgetCard(
                    currencyCode: viewModel.currencyCode(settings: settings.first),
                    quickBudgetPresets: viewModel.quickBudgetPresets,
                    parsedBudget: viewModel.parsedBudget,
                    suggestedDailyBudget: viewModel.suggestedDailyBudget,
                    budgetText: $viewModel.budgetText
                )

                Spacer(minLength: 0)
            }
            .padding(.horizontal, DS.Spacing.section)
            .padding(.vertical, DS.Spacing.lg)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            viewModel.bind(dependencies: dependencies)
            viewModel.bootstrap(settings: settings.first)
        }
        .onChange(of: viewModel.budgetText) { _, _ in
            viewModel.saveBudgetIfValid()
        }
        .animation(DS.Motion.entrance, value: (viewModel.parsedBudget ?? 0) > 0)
    }
}

#Preview {
    OnboardingView()
}
