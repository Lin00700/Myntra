import Foundation
import Mobile
import Network
import NetworkExtension

/// Runs the Core in the tunnel's own process, on the profile and VPN options
/// the app last saved to the App Group, and answers the app's Core calls.
final class PacketTunnelProvider: NEPacketTunnelProvider {
    /// iOS ends a packet tunnel past about 50 MiB; the Go heap gets less so its GC runs first.
    private static let memoryLimit: Int64 = 36 << 20

    private let events = EventQueue()
    private var pathMonitor: NWPathMonitor?

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        MobileLimitMemory(Self.memoryLimit)
        let state: TunnelState
        let initParams: String
        do {
            state = try TunnelState.load()
            let params: [String: Any] = [
                "home-dir": try AppGroup.homeDirectory().path,
                "version": ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
            ]
            initParams = String(decoding: try JSONSerialization.data(withJSONObject: params), as: UTF8.self)
        } catch {
            completionHandler(error)
            return
        }
        MobileQuickSetup(initParams, state.setupParams, ResultHandler { [weak self] answer in
            let message = String(decoding: answer, as: UTF8.self)
            guard message.isEmpty else {
                completionHandler(PacketTunnelError.core(message))
                return
            }
            self?.applyLiveSettings(state.updateParams) {
                self?.connect(TunnelSettings(options: state.vpnOptions), completionHandler)
            }
        })
    }

    /// The profile on disk holds the mixed port, mode and the like as of its
    /// last full setup; the app changes them since in its Core's memory only.
    private func applyLiveSettings(_ params: String?, then next: @escaping () -> Void) {
        guard let params else {
            next()
            return
        }
        MobileInvokeMethod(#"{"method":"config.update","arguments":"# + params + "}", ResultHandler { _ in next() })
    }

    override func stopTunnel(with reason: NEProviderStopReason, completionHandler: @escaping () -> Void) {
        pathMonitor?.cancel()
        pathMonitor = nil
        events.detach()
        MobileStopTun()
        completionHandler()
    }

    override func handleAppMessage(_ messageData: Data, completionHandler: ((Data?) -> Void)?) {
        guard let (message, payload) = TunnelMessage.decode(messageData) else {
            completionHandler?(nil)
            return
        }
        switch message {
        case .invoke:
            MobileInvokeMethod(String(decoding: payload, as: UTF8.self), ResultHandler { completionHandler?($0) })
        case .events:
            events.take { completionHandler?($0) }
        case .detach:
            events.detach()
            completionHandler?(nil)
        }
    }

    private func connect(_ settings: TunnelSettings, _ completionHandler: @escaping (Error?) -> Void) {
        setTunnelNetworkSettings(settings.network()) { [weak self] error in
            if let error {
                completionHandler(error)
                return
            }
            let fd = MobileTunnelFileDescriptor()
            guard fd >= 0,
                  MobileStartTun(fd, settings.options.stack, settings.address, settings.coreDns, settings.coreOptions)
            else {
                completionHandler(PacketTunnelError.tun)
                return
            }
            self?.watchNetwork()
            completionHandler(nil)
        }
    }

    private func watchNetwork() {
        let monitor = NWPathMonitor()
        var current: Network.NWPath?
        monitor.pathUpdateHandler = { path in
            defer { current = path }
            guard let previous = current, path.status == .satisfied, path != previous else {
                return
            }
            MobileResetNetwork()
        }
        monitor.start(queue: DispatchQueue(label: "PacketTunnel.network"))
        pathMonitor = monitor
    }
}

enum PacketTunnelError: LocalizedError {
    case core(String)
    case tun

    var errorDescription: String? {
        switch self {
        case let .core(message):
            return message
        case .tun:
            return "The Core did not take the tunnel's interface"
        }
    }
}
