//
//  NavToolBar.swift
//  Family Helper
//
//  Created by Артур Шитиков on 13.02.26.
//

import SwiftUI

struct NavToolBar: ToolbarContent {
    let selectedScreen: AppCoordinator.RootScreen
    let hasBudget: Bool
    let onTapHome: () -> Void
    let onTapSetup: () -> Void
    let onTapSettings: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .bottomBar) {
            Button(action: onTapHome) {
                Label("Home", systemImage: selectedScreen == .home ? "house.fill" : "house")
            }
            .disabled(!hasBudget)
        }
        ToolbarItem(placement: .bottomBar) {
            Button(action: onTapSetup) {
                Label("Open setup", systemImage: selectedScreen == .onboarding ? "gearshape.fill" : "gearshape")
            }
            .labelStyle(.iconOnly)
        }
        
        ToolbarItem(placement: .bottomBar) {
            Button(action: onTapSettings) {
                Label("Open settings", systemImage: selectedScreen == .settings ? "gearshape.fill" : "gearshape")
            }
            .labelStyle(.iconOnly)
        }

    }
}
