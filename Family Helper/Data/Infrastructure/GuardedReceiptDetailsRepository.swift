//
//  GuardedReceiptDetailsRepository.swift
//  Family Helper
//
//  Created by Артур Шитиков on 12.02.26.
//

import Foundation

struct GuardedReceiptDetailsRepository: ReceiptDetailsRepository {
    private let base: any ReceiptDetailsRepository
    private let accessGuard: any RemoteReceiptAccessGuard
    private let endpoints: [URL]

    init(
        base: any ReceiptDetailsRepository,
        accessGuard: any RemoteReceiptAccessGuard,
        endpoints: [URL]
    ) {
        self.base = base
        self.accessGuard = accessGuard
        self.endpoints = endpoints
    }

    func fetchDetails(for qrReceipt: ParsedReceipt) async throws -> ParsedReceipt? {
        for endpoint in endpoints {
            let decision = await accessGuard.preflight(endpoint: endpoint)
            if case let .block(reason) = decision {
                throw ReceiptDetailsFetchError.blocked(reason: reason, endpoint: endpoint)
            }
        }

        do {
            return try await base.fetchDetails(for: qrReceipt)
        } catch {
            guard let endpoint = endpoints.first else { throw error }
            if let decision = await accessGuard.evaluateFailure(error, endpoint: endpoint),
               case let .block(reason) = decision {
                throw ReceiptDetailsFetchError.blocked(reason: reason, endpoint: endpoint)
            }
            throw error
        }
    }
}

