import Foundation
import NetworkExtension

/// Starts and stops the packet tunnel, newest request first, and reports what
/// really runs: a start that never connects fails, a tunnel someone else ends
/// stops the run, and one connected from Settings joins it.
final class TunnelController {
    enum Failure: String {
        case vpnPermission = "vpn_permission"
        case service
    }

    private enum Phase {
        case idle, preparing, connecting
    }

    var onConnected: ((NETunnelProviderSession) -> Void)?
    var onDisconnected: (() -> Void)?
    var onStopped: ((Failure?) -> Void)?

    private(set) var isRunRequested = false
    private var manager: NETunnelProviderManager?
    private var observer: NSObjectProtocol?
    private var waiting: [() -> Void]? = []
    private var phase = Phase.idle
    private var attempt = 0
    private var connected = false
    private var stopRequested = false
    private var restart = false

    private var providerBundleIdentifier: String {
        (Bundle.main.bundleIdentifier ?? "") + ".PacketTunnel"
    }

    init() {
        NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
            DispatchQueue.main.async {
                if let error {
                    NSLog("Myntra: unable to load the VPN configuration: \(error)")
                }
                self?.loaded(managers ?? [])
            }
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    var session: NETunnelProviderSession? {
        connected ? manager?.connection as? NETunnelProviderSession : nil
    }

    var runTime: Int {
        guard isRunRequested, connected, let date = manager?.connection.connectedDate else {
            return 0
        }
        return Int(date.timeIntervalSince1970 * 1000)
    }

    func whenLoaded(_ action: @escaping () -> Void) {
        if waiting == nil {
            action()
        } else {
            waiting?.append(action)
        }
    }

    func start() {
        isRunRequested = true
        whenLoaded { [self] in
            guard isRunRequested, phase == .idle else {
                return
            }
            if stopRequested {
                restart = true
                return
            }
            guard !connected else {
                return
            }
            attempt += 1
            let current = attempt
            phase = .preparing
            prepare { [self] error in
                guard current == attempt, phase == .preparing else {
                    return
                }
                phase = .idle
                guard isRunRequested else {
                    return
                }
                if let error {
                    fail(.vpnPermission, error)
                    return
                }
                do {
                    try manager?.connection.startVPNTunnel()
                    phase = .connecting
                } catch {
                    fail(.service, error)
                }
            }
        }
    }

    func stop() {
        isRunRequested = false
        restart = false
        whenLoaded { [self] in
            guard !isRunRequested else {
                return
            }
            phase = .idle
            guard let connection = manager?.connection,
                  connection.status != .disconnected, connection.status != .invalid
            else {
                return
            }
            stopRequested = true
            connection.stopVPNTunnel()
        }
    }

    private func fail(_ failure: Failure, _ error: Error) {
        NSLog("Myntra: unable to start the VPN: \(error)")
        isRunRequested = false
        onStopped?(failure)
    }

    private func loaded(_ managers: [NETunnelProviderManager]) {
        let manager = managers.first {
            ($0.protocolConfiguration as? NETunnelProviderProtocol)?.providerBundleIdentifier
                == providerBundleIdentifier
        }
        if let manager {
            adopt(manager)
            if manager.connection.status == .connected {
                connected = true
                isRunRequested = true
            }
        }
        let actions = waiting ?? []
        waiting = nil
        actions.forEach { $0() }
    }

    private func adopt(_ manager: NETunnelProviderManager) {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
        self.manager = manager
        observer = NotificationCenter.default.addObserver(
            forName: .NEVPNStatusDidChange,
            object: manager.connection,
            queue: .main
        ) { [weak self] _ in
            self?.statusChanged()
        }
    }

    private func prepare(_ done: @escaping (Error?) -> Void) {
        let manager = self.manager ?? NETunnelProviderManager()
        let configuration = manager.protocolConfiguration as? NETunnelProviderProtocol ?? NETunnelProviderProtocol()
        configuration.providerBundleIdentifier = providerBundleIdentifier
        configuration.serverAddress = "Myntra"
        manager.protocolConfiguration = configuration
        manager.localizedDescription = "Myntra"
        manager.isEnabled = true
        manager.saveToPreferences { error in
            if let error {
                DispatchQueue.main.async { done(error) }
                return
            }
            manager.loadFromPreferences { error in
                DispatchQueue.main.async { [self] in
                    if error == nil, self.manager !== manager {
                        adopt(manager)
                    }
                    done(error)
                }
            }
        }
    }

    private func statusChanged() {
        guard let connection = manager?.connection else {
            return
        }
        switch connection.status {
        case .connected:
            phase = .idle
            guard !connected else {
                return
            }
            if !isRunRequested {
                if stopRequested {
                    connection.stopVPNTunnel()
                    return
                }
                isRunRequested = true
            }
            connected = true
            if let session = connection as? NETunnelProviderSession {
                onConnected?(session)
            }
        case .disconnected, .invalid:
            disconnected()
        default:
            break
        }
    }

    private func disconnected() {
        let failed = phase == .connecting
        let wasConnected = connected
        connected = false
        stopRequested = false
        phase = .idle
        if restart {
            restart = false
            if wasConnected {
                onDisconnected?()
            }
            start()
            return
        }
        if isRunRequested {
            isRunRequested = false
            onStopped?(failed ? .service : nil)
        }
        if wasConnected {
            onDisconnected?()
        }
    }
}
