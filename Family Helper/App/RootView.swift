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
                    OnboardingView()
                case .settings:
                    SettingsView()
                }
            }
            .toolbar {
                NavToolBar(
                    selectedScreen: coordinator.rootScreen,
                    hasBudget: hasBudget,
                    onTapHome: openHome,
                    onTapSetup: openSetup,
                    onTapSettings: openSetings
                )
            }
        }
        .environment(\.appDependencies, dependencies)
        .onAppear {
            dependencies.budgetUseCases.ensureSettingsExists()
            coordinator.bootstrap(hasBudget: hasBudget, forceOnboarding: forceOnboarding)
        }
        .onChange(of: forceOnboarding) { _, newValue in
            coordinator.handleForceOnboardingChanged(newValue, hasBudget: hasBudget)
        }
        .onChange(of: hasBudget) { _, newValue in
            coordinator.handleBudgetAvailabilityChanged(newValue, forceOnboarding: forceOnboarding)
        }
    }

    private func openHome() {
        forceOnboarding = false
        coordinator.showHomeIfPossible(hasBudget: hasBudget)
    }

    private func openSetup() {
        forceOnboarding = true
        coordinator.showOnboarding()
    }
    
    private func openSetings() {
        forceOnboarding = false
        coordinator.showSettings()
    }
}

#Preview {
    RootView()
}
