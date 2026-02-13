//
//  RemoteReceiptAccessGuard.swift
//  Family Helper
//
//  Created by Артур Шитиков on 12.02.26.
//

import Foundation

enum VPNBlockPolicy {
    case blockIfTunnelDetected          // жестко блокировать remote-запросы при VPN
    case blockOnlyOnTLSFailure          // блокировать только если TLS реально упал
}


enum RemoteReceiptBlockReason: Equatable {
    case vpnTunnel(interface: String?)
    case proxyEnabled
    case tlsFailureUnderTunnel(code: Int?)
}

enum RemoteReceiptAccessDecision: Equatable {
    case allow
    case block(RemoteReceiptBlockReason)
}

protocol RemoteReceiptAccessGuard {
    func preflight(endpoint: URL) async -> RemoteReceiptAccessDecision
    func evaluateFailure(_ error: Error, endpoint: URL) async -> RemoteReceiptAccessDecision?
}

enum ReceiptDetailsFetchError: LocalizedError {
    case blocked(reason: RemoteReceiptBlockReason, endpoint: URL)

    var reason: RemoteReceiptBlockReason {
        switch self {
        case .blocked(let reason, _): return reason
        }
    }

    var errorDescription: String? {
        switch self {
        case .blocked(let reason, let endpoint):
            switch reason {
            case .vpnTunnel:
                return "Remote check blocked: VPN tunnel detected (\(endpoint.host ?? endpoint.absoluteString))."
            case .proxyEnabled:
                return "Remote check blocked: proxy/VPN detected (\(endpoint.host ?? endpoint.absoluteString))."
            case .tlsFailureUnderTunnel(let code):
                return "Remote check blocked: TLS failed under tunnel (\(code.map(String.init) ?? "-"))."
            }
        }
    }
}
