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
    var onStopped: ((Failure?, String?) -> Void)?

    private(set) var isRunRequested = false
    private var manager: NETunnelProviderManager?
    private var observer: NSObjectProtocol?
    private var waiting: [() -> Void]? = []
    private var phase = Phase.idle
    private var attempt = 0
    private var connected = false
    private var stopRequested = false
    private var restart = false
    private var syncGeneration = 0
    private var pendingLargeSync: TunnelSyncBundle?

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

    /// Hands the current state and the files it names to a connected tunnel,
    /// for a build without the shared App Group container.
    func pushStateIfConnected(_ completion: @escaping () -> Void) {
        guard !AppGroup.isShared, let session else {
            completion()
            return
        }
        DispatchQueue.global(qos: .utility).async {
            do {
                let bundle = try TunnelState.stateBundle()
                let semaphore = DispatchSemaphore(value: 0)
                TunnelSyncSender.push(bundle, to: session, waitForReady: false) { error in
                    if let error {
                        NSLog("Myntra: unable to sync the tunnel state: \(error)")
                    }
                    semaphore.signal()
                }
                _ = semaphore.wait(timeout: .now() + 30)
            } catch {
                NSLog("Myntra: unable to prepare the tunnel state: \(error)")
            }
            completion()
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
            pendingLargeSync = nil
            if AppGroup.isShared {
                prepare(providerConfiguration: nil) { [self] error in
                    guard current == attempt, phase == .preparing else {
                        return
                    }
                    guard isRunRequested else {
                        phase = .idle
                        return
                    }
                    if let error {
                        phase = .idle
                        fail(.vpnPermission, error, stage: "prepare")
                        return
                    }
                    phase = .idle
                    guard isRunRequested else {
                        return
                    }
                    do {
                        try manager?.connection.startVPNTunnel()
                        phase = .connecting
                    } catch {
                        fail(.service, error, stage: "start")
                    }
                }
                return
            }
            startWithDirectTransfer(current)
        }
    }

    /// Without a shared container the state and the small files the Core reads
    /// are packed before the tunnel starts and handed over in the start
    /// options, and saved in the VPN configuration for starts from Settings.
    /// Waiting for a provider-message handshake during startup is avoided
    /// because some iOS versions do not deliver those messages until the
    /// provider's completion handler has been called.
    private func startWithDirectTransfer(_ current: Int) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let result: Result<TunnelSyncBundle, Error> = Result { try TunnelState.buildSyncBundle() }
            DispatchQueue.main.async {
                guard let self, current == self.attempt, self.phase == .preparing else {
                    return
                }
                guard self.isRunRequested else {
                    self.phase = .idle
                    return
                }
                let bundle: TunnelSyncBundle
                switch result {
                case let .success(value):
                    bundle = value
                case let .failure(error):
                    self.phase = .idle
                    self.fail(.service, error, stage: "bundle")
                    return
                }
                let transfer = TunnelController.makeDirectTransfer(bundle)
                NSLog(
                    "Myntra: direct transfer packs \(transfer.inlinedCount) files (\(transfer.inlinedBytes) bytes) inline, \(transfer.remainingBytes) bytes deferred"
                )
                self.prepare(providerConfiguration: transfer.providerConfiguration) { error in
                    guard current == self.attempt, self.phase == .preparing else {
                        return
                    }
                    guard self.isRunRequested else {
                        self.phase = .idle
                        return
                    }
                    if let error {
                        self.phase = .idle
                        self.fail(.vpnPermission, error, stage: "prepare")
                        return
                    }
                    self.phase = .idle
                    guard self.isRunRequested else {
                        return
                    }
                    guard let connection = self.manager?.connection else {
                        self.fail(
                            .service,
                            TunnelSyncError.invalidBundle("the VPN configuration is not ready"),
                            stage: "start"
                        )
                        return
                    }
                    do {
                        try connection.startVPNTunnel(options: transfer.options)
                        self.phase = .connecting
                        self.pendingLargeSync = transfer.remaining
                    } catch {
                        self.fail(.service, error, stage: "start")
                    }
                }
            }
        }
    }

    private static let directFileBudget = 4 << 20
    private static let providerConfigFileBudget = 1 << 20
    /// The system rejects a saved VPN configuration past about 512 KiB.
    private static let providerConfigBudget = 512 << 10

    private struct DirectTransfer {
        let options: [String: NSObject]
        let providerConfiguration: [String: NSObject]?
        let remaining: TunnelSyncBundle?
        let inlinedCount: Int
        let inlinedBytes: Int
        let remainingBytes: Int
    }

    private static func fileEntries(_ files: [String: Data], mtimes: [String: Double]) -> NSDictionary {
        var entries: [String: NSObject] = [:]
        for (rel, data) in files {
            let entry: [String: NSObject] = [
                "data": data as NSData,
                "mtime": NSNumber(value: mtimes[rel] ?? Date().timeIntervalSince1970),
            ]
            entries[rel] = entry as NSDictionary
        }
        return entries as NSDictionary
    }

    private static func plistSize(of dictionary: [String: NSObject]) -> Int {
        guard let data = try? PropertyListSerialization.data(
            fromPropertyList: dictionary as NSDictionary,
            format: .binary,
            options: 0
        ) else {
            return Int.max
        }
        return data.count
    }

    private static func makeDirectTransfer(_ bundle: TunnelSyncBundle) -> DirectTransfer {
        var inline: [String: Data] = [:]
        var deferred: [String: Data] = [:]
        var inlineBytes = 0
        var deferredBytes = 0
        // config.yaml is the file the Core always starts from, so it goes first.
        let names = bundle.files.keys.sorted { lhs, rhs in
            if lhs == "config.yaml" { return rhs != "config.yaml" }
            if rhs == "config.yaml" { return false }
            return lhs < rhs
        }
        for rel in names {
            guard let data = bundle.files[rel] else {
                continue
            }
            if rel == "config.yaml" || inlineBytes + data.count <= directFileBudget {
                inline[rel] = data
                inlineBytes += data.count
            } else {
                deferred[rel] = data
                deferredBytes += data.count
            }
        }
        var options: [String: NSObject] = [
            "sourceHome": bundle.sourceHome as NSString,
            "directories": bundle.directories as NSArray,
            "files": fileEntries(inline, mtimes: bundle.mtimes),
        ]
        if let state = bundle.state {
            options["state"] = state as NSString
        }
        let remaining: TunnelSyncBundle?
        if deferred.isEmpty {
            remaining = nil
        } else {
            remaining = TunnelSyncBundle(
                sourceHome: bundle.sourceHome,
                state: nil,
                files: deferred,
                mtimes: bundle.mtimes.filter { deferred.keys.contains($0.key) },
                directories: bundle.directories
            )
        }
        // The system keeps providerConfiguration with the VPN configuration, so
        // it stays small: sourceHome + state, plus config.yaml when it fits.
        var provider: [String: NSObject] = [
            "sourceHome": bundle.sourceHome as NSString,
            "directories": bundle.directories as NSArray,
        ]
        if let state = bundle.state {
            provider["state"] = state as NSString
        }
        if let config = inline["config.yaml"],
           config.count <= providerConfigFileBudget,
           let mtime = bundle.mtimes["config.yaml"] {
            var withConfig = provider
            withConfig["files"] = fileEntries(["config.yaml": config], mtimes: ["config.yaml": mtime])
            if plistSize(of: withConfig) <= providerConfigBudget {
                provider = withConfig
            }
        }
        if plistSize(of: provider) > providerConfigBudget {
            var minimal: [String: NSObject] = ["sourceHome": bundle.sourceHome as NSString]
            if let state = bundle.state {
                minimal["state"] = state as NSString
            }
            provider = minimal
        }
        let configuration: [String: NSObject]? = plistSize(of: provider) <= providerConfigBudget ? provider : nil
        if configuration == nil {
            NSLog("Myntra: the tunnel state is too large to save in the VPN configuration")
        }
        return DirectTransfer(
            options: options,
            providerConfiguration: configuration,
            remaining: remaining,
            inlinedCount: inline.count,
            inlinedBytes: inlineBytes,
            remainingBytes: deferredBytes
        )
    }

    func stop() {
        isRunRequested = false
        restart = false
        syncGeneration += 1
        pendingLargeSync = nil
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

    private func fail(_ failure: Failure, _ error: Error, stage: String) {
        NSLog("Myntra: unable to start the VPN (\(stage)): \(error)")
        phase = .idle
        isRunRequested = false
        pendingLargeSync = nil
        onStopped?(failure, "\(stage): \(TunnelController.describe(error))")
    }

    /// The bare localizedDescription often hides the underlying error that
    /// names the real cause (a permission error, a Core setup rejection, ...).
    static func describe(_ error: Error) -> String {
        let ns = error as NSError
        var parts: [String] = []
        func append(_ text: String) {
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !parts.contains(trimmed) else {
                return
            }
            parts.append(trimmed)
        }
        append(ns.localizedDescription)
        var underlying = ns.userInfo[NSUnderlyingErrorKey] as? NSError
        var depth = 0
        while let current = underlying, depth < 4 {
            append(current.localizedDescription)
            underlying = current.userInfo[NSUnderlyingErrorKey] as? NSError
            depth += 1
        }
        if parts.isEmpty {
            parts.append("\(ns.domain) \(ns.code)")
        }
        return parts.joined(separator: " | ")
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

    private func prepare(providerConfiguration: [String: NSObject]?, _ done: @escaping (Error?) -> Void) {
        let manager = self.manager ?? NETunnelProviderManager()
        let configuration = manager.protocolConfiguration as? NETunnelProviderProtocol ?? NETunnelProviderProtocol()
        configuration.providerBundleIdentifier = providerBundleIdentifier
        configuration.serverAddress = "Myntra"
        configuration.providerConfiguration = providerConfiguration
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
                // Files too large for the start options follow once the tunnel runs.
                if let pending = pendingLargeSync {
                    pendingLargeSync = nil
                    TunnelSyncSender.push(pending, to: session, waitForReady: false) { error in
                        if let error {
                            NSLog("Myntra: unable to sync the remaining tunnel files: \(error)")
                        }
                    }
                }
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
        let connection = manager?.connection
        connected = false
        stopRequested = false
        phase = .idle
        syncGeneration += 1
        pendingLargeSync = nil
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
            if failed {
                fetchDisconnectDetail(connection) { [weak self] detail in
                    self?.onStopped?(
                        .service,
                        detail ?? "disconnect: the tunnel ended before it connected"
                    )
                }
            } else {
                onStopped?(nil, nil)
            }
        }
        if wasConnected {
            onDisconnected?()
        }
    }

    /// The system keeps the error a tunnel provider passed to its start
    /// completion handler, along with its own refusal reasons, for this call.
    private func fetchDisconnectDetail(_ connection: NEVPNConnection?, _ completion: @escaping (String?) -> Void) {
        guard let connection else {
            completion(nil)
            return
        }
        if #available(iOS 16.0, *) {
            connection.fetchLastDisconnectError { error in
                DispatchQueue.main.async {
                    guard let error else {
                        completion(nil)
                        return
                    }
                    completion("disconnect: \(TunnelController.describe(error))")
                }
            }
        } else {
            completion(nil)
        }
    }
}

enum TunnelSyncError: LocalizedError {
    case invalidBundle(String)
    case rejected(String)
    case timeout(String)

    var errorDescription: String? {
        switch self {
        case let .invalidBundle(reason):
            return "Unable to prepare the tunnel state: \(reason)"
        case let .rejected(reason):
            return "The tunnel refused the configuration: \(reason)"
        case let .timeout(what):
            return "Timed out waiting for the tunnel: \(what)"
        }
    }
}

/// Sends the state and files to a tunnel without a shared App Group container,
/// in chunks small enough for a provider message. Pushes run one at a time.
enum TunnelSyncSender {
    private static let queue = DispatchQueue(label: "Myntra.TunnelSync", qos: .userInitiated)
    private static let chunkSize = 96 * 1024

    static func push(
        _ bundle: TunnelSyncBundle,
        to session: NETunnelProviderSession,
        waitForReady: Bool,
        completion: @escaping (Error?) -> Void
    ) {
        queue.async {
            let watch = Date()
            do {
                if waitForReady {
                    try waitReady(session)
                }
                try begin(bundle, session)
                for rel in bundle.files.keys.sorted() {
                    guard let data = bundle.files[rel] else {
                        continue
                    }
                    try sendFile(rel: rel, data: data, to: session)
                }
                _ = try send(.syncCommit, Data(), to: session)
                let elapsed = Int(Date().timeIntervalSince(watch) * 1000)
                NSLog(
                    "Myntra: synced \(bundle.files.count) files (\(bundle.totalBytes) bytes) to the tunnel in \(elapsed) ms"
                )
                completion(nil)
            } catch {
                completion(error)
            }
        }
    }

    private static func waitReady(_ session: NETunnelProviderSession) throws {
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if (try? send(.syncReady, Data(), to: session, timeout: 1)) != nil {
                return
            }
            Thread.sleep(forTimeInterval: 0.15)
        }
        throw TunnelSyncError.timeout("the tunnel extension did not start")
    }

    private static func begin(_ bundle: TunnelSyncBundle, _ session: NETunnelProviderSession) throws {
        let files: [[String: Any]] = bundle.files.map { entry in
            [
                "path": entry.key,
                "size": entry.value.count,
                "mtime": bundle.mtimes[entry.key] ?? Date().timeIntervalSince1970,
            ]
        }
        var object: [String: Any] = [
            "sourceHome": bundle.sourceHome,
            "paths": bundle.directories,
            "files": files,
        ]
        if let state = bundle.state {
            object["state"] = state
        }
        let payload = try JSONSerialization.data(withJSONObject: object)
        _ = try send(.syncBegin, payload, to: session)
    }

    private static func sendFile(rel: String, data: Data, to session: NETunnelProviderSession) throws {
        guard !data.isEmpty else {
            return
        }
        let name = Data(rel.utf8)
        guard name.count <= Int(UInt16.max) else {
            throw TunnelSyncError.invalidBundle("path too long: \(rel)")
        }
        var offset = 0
        while offset < data.count {
            let end = min(offset + chunkSize, data.count)
            let chunk = data.subdata(in: offset ..< end)
            var payload = Data(capacity: 2 + name.count + 8 + chunk.count)
            payload.append(UInt8((name.count >> 8) & 0xFF))
            payload.append(UInt8(name.count & 0xFF))
            payload.append(name)
            var bigOffset = UInt64(offset).bigEndian
            withUnsafeBytes(of: &bigOffset) { payload.append(contentsOf: $0) }
            payload.append(chunk)
            _ = try send(.syncChunk, payload, to: session)
            offset = end
        }
    }

    private static func send(
        _ message: TunnelMessage,
        _ payload: Data,
        to session: NETunnelProviderSession,
        timeout: TimeInterval = 20
    ) throws -> Data {
        let semaphore = DispatchSemaphore(value: 0)
        var reply: Data?
        do {
            try session.sendProviderMessage(message.encode(payload)) { response in
                reply = response
                semaphore.signal()
            }
        } catch {
            throw error
        }
        if semaphore.wait(timeout: .now() + timeout) == .timedOut {
            throw TunnelSyncError.timeout("the tunnel did not answer \(message)")
        }
        guard let reply else {
            throw TunnelSyncError.rejected("the tunnel refused \(message)")
        }
        if message != .syncReady,
           let object = try? JSONSerialization.jsonObject(with: reply) as? [String: Any],
           (object["ok"] as? Bool) == false
        {
            throw TunnelSyncError.rejected(object["error"] as? String ?? "the tunnel refused the configuration")
        }
        return reply
    }
}
