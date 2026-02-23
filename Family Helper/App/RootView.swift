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
    @AppStorage(AppFlowState.hasCompletedOnboardingKey) private var hasCompletedOnboarding = false
    @StateObject private var coordinator = AppCoordinator()

    private var hasBudget: Bool {
        guard let settings = budgetSettings.first else { return false }
        return settings.monthlyBudget > 0
    }

    var body: some View {
        let dependencies = AppDependencies(
            container: AppContainer(modelContext: modelContext)
        )

        NavigationStack(path: $coordinator.path) {
            Group {
                switch coordinator.rootScreen {
                case .home:
                    HomeView()
                case .onboarding:
                    OnboardingView(viewModel: OnboardingViewModel(useCases: dependencies.budgetUseCases))
                case .settings:
                    SettingsView(onStartOver: startOverFromSettings,viewModel: SettingsViewModel(useCases: dependencies.budgetUseCases))
                }
            }
            .toolbar {
                NavToolBar(
                    selectedScreen: coordinator.rootScreen,
                    hasBudget: hasBudget,
                    onTapHome: openHome,
                    onTapSettings: openSetings
                )
            }
        }
        .environment(\.appDependencies, dependencies)
        .onAppear {
            dependencies.budgetUseCases.ensureSettingsExists()
            if hasBudget {
                hasCompletedOnboarding = true
            }
            coordinator.bootstrap(hasCompletedOnboarding: hasCompletedOnboarding)
        }
        .onChange(of: hasBudget) { _, newValue in
            if newValue && !hasCompletedOnboarding {
                hasCompletedOnboarding = true
            }
        }
        .onChange(of: hasCompletedOnboarding) { _, newValue in
            coordinator.handleOnboardingCompletionChanged(newValue)
        }
    }

    private func openHome() {
        coordinator.showHomeIfPossible(hasCompletedOnboarding: hasCompletedOnboarding)
    }

    private func openSetings() {
        coordinator.showSettings()
    }

    private func startOverFromSettings() {
        hasCompletedOnboarding = false
        coordinator.showOnboarding()
    }
}

#Preview {
    RootView()
}
