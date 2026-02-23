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

    func bootstrap(hasCompletedOnboarding: Bool) {
        syncRootScreen(hasCompletedOnboarding: hasCompletedOnboarding)
    }

    func handleOnboardingCompletionChanged(_ hasCompletedOnboarding: Bool) {
        syncRootScreen(hasCompletedOnboarding: hasCompletedOnboarding)
    }

    func showHomeIfPossible(hasCompletedOnboarding: Bool) {
        guard hasCompletedOnboarding else {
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

    private func resolveRootScreen(hasCompletedOnboarding: Bool) -> RootScreen {
        if !hasCompletedOnboarding {
            return .onboarding
        }

        return .home
    }

    private func syncRootScreen(hasCompletedOnboarding: Bool) {
        let target = resolveRootScreen(hasCompletedOnboarding: hasCompletedOnboarding)

        // Keep settings stable when reactive state updates happen in RootView.
        if rootScreen == .settings {
            return
        }

        setRootScreen(target)
    }

    private func setRootScreen(_ target: RootScreen) {
        rootScreen = target
        path = NavigationPath()
    }
}
