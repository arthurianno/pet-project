//
//  AppContainer.swift
//  Family Helper
//
//  Created by Arthur on 11.02.26.
//

import Foundation
import SwiftData

struct AppContainer {
    let budgetUseCases: BudgetUseCases
    let receiptParsingUseCase: ReceiptParsingUseCase
    let receiptDetailsRepository: (any ReceiptDetailsRepository)?

    init(modelContext: ModelContext, calendar: Calendar = .current) {
        let repository = SwiftDataBudgetRepository(modelContext: modelContext, calendar: calendar)
        self.budgetUseCases = BudgetUseCases(repository: repository, calendar: calendar)

        var receiptRepositories: [any ReceiptDetailsRepository] = []
        var remoteEndpoints: [URL] = []

        if let config = ProverkaChekaAPIConfiguration.fromEnvironment() {
            receiptRepositories.append(ProverkaChekaReceiptDetailsRepository(configuration: config))
            remoteEndpoints.append(config.endpoint)
        }

        if let config = FNSAPIConfiguration.fromEnvironment() {
            receiptRepositories.append(FNSReceiptDetailsRepository(configuration: config))
            remoteEndpoints.append(config.baseURL)
        }

        if receiptRepositories.isEmpty {
            self.receiptDetailsRepository = nil
        } else {
            let chained = ChainedReceiptDetailsRepository(repositories: receiptRepositories)
            let accessGuard = DefaultRemoteReceiptAccessGuard(policy: .blockOnlyOnTLSFailure)
            self.receiptDetailsRepository = GuardedReceiptDetailsRepository(
                base: chained,
                accessGuard: accessGuard,
                endpoints: remoteEndpoints
            )
        }

        self.receiptParsingUseCase = ReceiptParsingUseCase(
            detailsRepository: receiptDetailsRepository
        )
    }
}
