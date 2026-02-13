//
//  Family_HelperApp.swift
//  Family Helper
//
//  Created by Артур Шитиков on 11.02.26.
//

import SwiftUI
import SwiftData

@main
struct Family_HelperApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }.modelContainer(for: [BudgetSettings.self, Expense.self])
    }
}
