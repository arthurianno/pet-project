//
//  AppCoordinator.swift
//  Family Helper
//
//  Created by Codex on 13.02.26.
//

import Foundation
import SwiftUI
import Combine

final class AppCoordinator: ObservableObject {
    enum RootScreen: Hashable {
        case home
        case onboarding
    }

    @Published private(set) var rootScreen: RootScreen = .onboarding
    @Published var path = NavigationPath()

    func bootstrap(hasBudget: Bool, forceOnboarding: Bool) {
        rootScreen = resolveRootScreen(hasBudget: hasBudget, forceOnboarding: forceOnboarding)
    }

    func handleForceOnboardingChanged(_ forceOnboarding: Bool, hasBudget: Bool) {
        if forceOnboarding {
            showOnboarding()
            return
        }

        if hasBudget {
            showHome()
        }
    }

    func handleBudgetAvailabilityChanged(_ hasBudget: Bool, forceOnboarding: Bool) {
        if !hasBudget {
            showOnboarding()
            return
        }

        if forceOnboarding {
            showOnboarding()
        }
    }

    func showHomeIfPossible(hasBudget: Bool) {
        guard hasBudget else {
            showOnboarding()
            return
        }

        showHome()
    }

    func showOnboarding() {
        rootScreen = .onboarding
        path = NavigationPath()
    }

    private func showHome() {
        rootScreen = .home
        path = NavigationPath()
    }

    private func resolveRootScreen(hasBudget: Bool, forceOnboarding: Bool) -> RootScreen {
        if forceOnboarding || !hasBudget {
            return .onboarding
        }

        return .home
    }
}
