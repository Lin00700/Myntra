import Foundation
import Network
import NetworkExtension

/// The interface Android's VpnService builds, as NetworkExtension settings,
/// and the address, DNS and options its Core takes with the descriptor.
struct TunnelSettings {
    private static let ipv4Address = "198.18.0.1"
    private static let ipv4Prefix = 30
    private static let ipv6Address = "fdfe:dcba:9876::1"
    private static let ipv6Prefix = 126
    private static let dns = "198.18.0.2"
    private static let dns6 = "fdfe:dcba:9876::2"
    private static let defaultMtu = 9000
    private static let mtuRange = 1280 ... 65535

    let options: VpnOptions

    var mtu: Int {
        guard let mtu = options.mtu, mtu > 0 else {
            return Self.defaultMtu
        }
        return min(max(mtu, Self.mtuRange.lowerBound), Self.mtuRange.upperBound)
    }

    var address: String {
        let ipv4 = "\(Self.ipv4Address)/\(Self.ipv4Prefix)"
        return options.ipv6 ? "\(ipv4),\(Self.ipv6Address)/\(Self.ipv6Prefix)" : ipv4
    }

    var coreDns: String {
        if options.dnsHijacking {
            return "0.0.0.0"
        }
        return options.ipv6 ? "\(Self.dns),\(Self.dns6)" : Self.dns
    }

    var coreOptions: String {
        let options: [String: Any] = [
            "mtu": mtu,
            "congestion-controller": self.options.congestionController ?? "",
        ]
        let data = (try? JSONSerialization.data(withJSONObject: options)) ?? Data("{}".utf8)
        return String(decoding: data, as: UTF8.self)
    }

    func network() -> NEPacketTunnelNetworkSettings {
        let settings = NEPacketTunnelNetworkSettings(tunnelRemoteAddress: "127.0.0.1")
        settings.mtu = NSNumber(value: mtu)

        let ipv4 = NEIPv4Settings(addresses: [Self.ipv4Address], subnetMasks: [Self.mask(Self.ipv4Prefix)])
        ipv4.includedRoutes = routes(ipv4: true) as? [NEIPv4Route]
        settings.ipv4Settings = ipv4

        // Android blocks a family a VPN leaves out; iOS sends it around the tunnel.
        let ipv6 = NEIPv6Settings(addresses: [Self.ipv6Address], networkPrefixLengths: [NSNumber(value: Self.ipv6Prefix)])
        ipv6.includedRoutes = options.ipv6 ? routes(ipv4: false) as? [NEIPv6Route] : [NEIPv6Route.default()]
        settings.ipv6Settings = ipv6

        let dns = NEDNSSettings(servers: options.ipv6 ? [Self.dns, Self.dns6] : [Self.dns])
        dns.matchDomains = [""]
        settings.dnsSettings = dns

        if options.systemProxy {
            let proxy = NEProxySettings()
            let server = NEProxyServer(address: "127.0.0.1", port: options.port)
            proxy.httpEnabled = true
            proxy.httpServer = server
            proxy.httpsEnabled = true
            proxy.httpsServer = server
            proxy.exceptionList = options.bypassDomain
            proxy.matchDomains = [""]
            settings.proxySettings = proxy
        }
        return settings
    }

    /// A family missing from a route list that names others had all its routes excluded.
    private func routes(ipv4: Bool) -> [NSObject] {
        let everything: NSObject = ipv4 ? NEIPv4Route.default() : NEIPv6Route.default()
        let listed = options.routeAddress ?? []
        if listed.isEmpty {
            return [everything]
        }
        var routes: [NSObject] = []
        for cidr in listed {
            let parts = cidr.split(separator: "/", maxSplits: 1).map(String.init)
            guard parts.count == 2, let prefix = Int(parts[1]) else {
                return [everything]
            }
            if IPv4Address(parts[0]) != nil {
                guard prefix >= 0, prefix <= 32 else {
                    return [everything]
                }
                if ipv4 {
                    routes.append(NEIPv4Route(destinationAddress: parts[0], subnetMask: Self.mask(prefix)))
                }
            } else if IPv6Address(parts[0]) != nil {
                guard prefix >= 0, prefix <= 128 else {
                    return [everything]
                }
                if !ipv4 {
                    routes.append(NEIPv6Route(destinationAddress: parts[0], networkPrefixLength: NSNumber(value: prefix)))
                }
            } else {
                return [everything]
            }
        }
        return routes
    }

    private static func mask(_ prefix: Int) -> String {
        let bits: UInt32 = prefix == 0 ? 0 : UInt32.max << (32 - UInt32(prefix))
        return (0 ..< 4).map { String((bits >> (24 - 8 * UInt32($0))) & 0xFF) }.joined(separator: ".")
    }
}
