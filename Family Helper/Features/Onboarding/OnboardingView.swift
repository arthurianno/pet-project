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

    @StateObject private var viewModel: OnboardingViewModel
    
    init(viewModel : OnboardingViewModel){
        _viewModel = StateObject(wrappedValue: viewModel)
    }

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

                OnboardingContinueButton(
                    isEnabled: viewModel.isContinueEnabled,
                    action: viewModel.continueTapped
                )
            }
            .padding(.horizontal, DS.Spacing.section)
            .padding(.vertical, DS.Spacing.lg)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            viewModel.bootstrap(settings: settings.first)
        }
        .animation(DS.Motion.entrance, value: (viewModel.parsedBudget ?? 0) > 0)
    }
}

