//
//  DefaultRemoteReceiptAccessGuard.swift
//  Family Helper
//
//  Created by Артур Шитиков on 12.02.26.
//

import Foundation

final class DefaultRemoteReceiptAccessGuard: RemoteReceiptAccessGuard {
    private let policy: VPNBlockPolicy

    init(policy: VPNBlockPolicy = .blockIfTunnelDetected) {
        self.policy = policy
    }

    func preflight(endpoint: URL) async -> RemoteReceiptAccessDecision {
        switch policy {
        case .blockOnlyOnTLSFailure:
            // Do not block pre-emptively; block only after real TLS failure.
            return .allow
        case .blockIfTunnelDetected:
            let tunnelInterface = currentTunnelInterfaceName()
            let hasProxy = hasSystemProxy()

            if hasProxy {
                return .block(.proxyEnabled)
            }

            if let tunnelInterface {
                return .block(.vpnTunnel(interface: tunnelInterface))
            }

            return .allow
        }
    }

    func evaluateFailure(_ error: Error, endpoint: URL) async -> RemoteReceiptAccessDecision? {
        guard isTLSFailure(error) else { return nil }

        let tunnelInterface = currentTunnelInterfaceName()
        let hasProxy = hasSystemProxy()
        guard tunnelInterface != nil || hasProxy else { return nil }

        return .block(.tlsFailureUnderTunnel(code: sslErrorCode(from: error)))
    }

    private func currentTunnelInterfaceName() -> String? {
        var addressList: UnsafeMutablePointer<ifaddrs>? = nil
        guard getifaddrs(&addressList) == 0, let first = addressList else {
            return nil
        }
        defer { freeifaddrs(addressList) }

        var current: UnsafeMutablePointer<ifaddrs>? = first
        while let pointer = current {
            let flags = Int32(pointer.pointee.ifa_flags)
            let isUp = (flags & IFF_UP) != 0
            let isRunning = (flags & IFF_RUNNING) != 0

            if isUp, isRunning, let cName = pointer.pointee.ifa_name {
                let name = String(cString: cName).lowercased()
                if isTunnelLikeInterface(name) {
                    return name
                }
            }

            current = pointer.pointee.ifa_next
        }

        return nil
    }

    private func isTunnelLikeInterface(_ name: String) -> Bool {
        name.hasPrefix("utun")
        || name.hasPrefix("tun")
        || name.hasPrefix("tap")
        || name.contains("ipsec")
        || name.contains("ppp")
    }

    private func hasSystemProxy() -> Bool {
        guard let raw = CFNetworkCopySystemProxySettings()?.takeRetainedValue() as? [String: Any] else {
            return false
        }

        let keys = ["HTTPEnable", "HTTPSEnable", "SOCKSEnable", "ProxyAutoConfigEnable"]
        return keys.contains { (raw[$0] as? NSNumber)?.boolValue == true }
    }

    private func isTLSFailure(_ error: Error) -> Bool {
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain, ns.code == NSURLErrorSecureConnectionFailed {
            // -1200
            return true
        }
        if let ssl = sslErrorCode(from: error), ssl == -9816 {
            return true
        }
        return false
    }

    private func sslErrorCode(from error: Error) -> Int? {
        let ns = error as NSError

        if let code = ns.userInfo["_kCFStreamErrorCodeKey"] as? Int {
            return code
        }

        if let underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError {
            if let code = underlying.userInfo["_kCFNetworkCFStreamSSLErrorOriginalValue"] as? Int {
                return code
            }
            if let code = underlying.userInfo["_kCFStreamErrorCodeKey"] as? Int {
                return code
            }
        }

        return nil
    }
}
