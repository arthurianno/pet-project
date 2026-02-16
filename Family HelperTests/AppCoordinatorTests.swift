import Testing
@testable import Family_Helper

struct AppCoordinatorTests {
    @Test
    func bootstrapResolvesRootDeterministically() {
        let coordinator = AppCoordinator()

        coordinator.bootstrap(hasBudget: false, forceOnboarding: false)
        #expect(coordinator.rootScreen == .onboarding)

        coordinator.bootstrap(hasBudget: true, forceOnboarding: true)
        #expect(coordinator.rootScreen == .onboarding)

        coordinator.bootstrap(hasBudget: true, forceOnboarding: false)
        #expect(coordinator.rootScreen == .home)
    }

    @Test
    func forceOnboardingToggleUpdatesRootInBothDirections() {
        let coordinator = AppCoordinator()
        coordinator.bootstrap(hasBudget: true, forceOnboarding: false)
        #expect(coordinator.rootScreen == .home)

        coordinator.handleForceOnboardingChanged(true, hasBudget: true)
        #expect(coordinator.rootScreen == .onboarding)

        coordinator.handleForceOnboardingChanged(false, hasBudget: true)
        #expect(coordinator.rootScreen == .home)
    }

    @Test
    func budgetAvailabilityToggleUpdatesRootInBothDirections() {
        let coordinator = AppCoordinator()
        coordinator.bootstrap(hasBudget: false, forceOnboarding: false)
        #expect(coordinator.rootScreen == .onboarding)

        coordinator.handleBudgetAvailabilityChanged(true, forceOnboarding: false)
        #expect(coordinator.rootScreen == .home)

        coordinator.handleBudgetAvailabilityChanged(false, forceOnboarding: false)
        #expect(coordinator.rootScreen == .onboarding)
    }

    @Test
    func showHomeIfPossibleFallsBackToOnboardingWithoutBudget() {
        let coordinator = AppCoordinator()

        coordinator.showHomeIfPossible(hasBudget: false)
        #expect(coordinator.rootScreen == .onboarding)

        coordinator.showHomeIfPossible(hasBudget: true)
        #expect(coordinator.rootScreen == .home)
    }
}
