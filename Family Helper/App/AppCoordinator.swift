//
//  AppCoordinator.swift
//  Family Helper
//
//  Created by Arthur on 13.02.26.
//

import Foundation
import SwiftUI
import Combine

final class AppCoordinator: ObservableObject {
    enum RootScreen: Hashable {
        case home
        case onboarding
        case settings
    }

    @Published private(set) var rootScreen: RootScreen = .onboarding
    @Published var path = NavigationPath()

    func bootstrap(hasBudget: Bool, forceOnboarding: Bool) {
        syncRootScreen(hasBudget: hasBudget, forceOnboarding: forceOnboarding)
    }

    func handleForceOnboardingChanged(_ forceOnboarding: Bool, hasBudget: Bool) {
        syncRootScreen(hasBudget: hasBudget, forceOnboarding: forceOnboarding)
    }

    func handleBudgetAvailabilityChanged(_ hasBudget: Bool, forceOnboarding: Bool) {
        syncRootScreen(hasBudget: hasBudget, forceOnboarding: forceOnboarding)
    }

    func showHomeIfPossible(hasBudget: Bool) {
        guard hasBudget else {
            showOnboarding()
            return
        }

        showHome()
    }
    
    func showSettings() {
        setRootScreen(.settings)
    }

    func showOnboarding() {
        setRootScreen(.onboarding)
    }

    private func showHome() {
        setRootScreen(.home)
    }

    private func resolveRootScreen(hasBudget: Bool, forceOnboarding: Bool) -> RootScreen {
        if forceOnboarding || !hasBudget {
            return .onboarding
        }

        return .home
    }

    private func syncRootScreen(hasBudget: Bool, forceOnboarding: Bool) {
        setRootScreen(resolveRootScreen(hasBudget: hasBudget, forceOnboarding: forceOnboarding))
    }

    private func setRootScreen(_ target: RootScreen) {
        rootScreen = target
        path = NavigationPath()
    }
}
