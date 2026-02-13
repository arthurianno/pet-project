//
//  RootView.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var budgetSettings: [BudgetSettings]
    @AppStorage(AppFlowState.forceOnboardingKey) private var forceOnboarding = false

    private var container: AppContainer {
        AppContainer(modelContext: modelContext)
    }

    var body: some View {
        Group {
            if shouldShowHome {
                HomeView()
            } else {
                OnboardingView()
            }
        }
        .onAppear {
            container.budgetUseCases.ensureSettingsExists()
        }
    }

    private var shouldShowHome: Bool {
        guard let settings = budgetSettings.first else { return false }
        return settings.monthlyBudget > 0 && !forceOnboarding
    }
}

#Preview {
    RootView()
}
