import Foundation
import Mobile
import Network
import NetworkExtension

/// Runs the Core in the tunnel's own process, on the profile and VPN options
/// the app last synced, and answers the app's Core calls.
///
/// With the App Group container it reads the shared tunnel state directly.
/// Without one, the app hands the state and the small files the Core reads in
/// the start options (and keeps a copy in the VPN configuration for starts
/// from Settings), which are written to this tunnel's own sandbox before the
/// Core starts. Larger files and later changes follow over provider messages.
final class PacketTunnelProvider: NEPacketTunnelProvider {
    /// iOS ends a packet tunnel past about 50 MiB; the Go heap gets less so its GC runs first.
    private static let memoryLimit: Int64 = 36 << 20
    private static let syncTimeout: TimeInterval = 25

    private struct PendingFile {
        let size: Int
        let mtime: Double
        let url: URL
    }

    private struct DirectFile {
        let data: Data
        let mtime: Double
    }

    private struct DirectPayload {
        let sourceHome: String
        let state: String?
        let directories: [String]
        let files: [String: DirectFile]
    }

    private let events = EventQueue()
    private var pathMonitor: NWPathMonitor?

    private let syncQueue = DispatchQueue(label: "Myntra.PacketTunnel.sync")
    private let pathLock = NSLock()
    private var sourceHome = ""
    private var sourceHomeLoaded = false
    private var awaitingStart = false
    private var committed = false
    private var pendingStart: (() -> Void)?
    private var pendingStartTimeout: DispatchWorkItem?
    private var pendingFiles: [String: PendingFile] = [:]

    override func startTunnel(options: [String: NSObject]?, completionHandler: @escaping (Error?) -> Void) {
        MobileLimitMemory(Self.memoryLimit)
        // The app hands the state and the small files it reads in the start
        // options, and keeps a copy in the VPN configuration so a start from
        // Settings has them too. Those are applied before the Core starts, so
        // no provider message has to arrive while startTunnel is pending.
        var direct: DirectPayload?
        if let options {
            direct = Self.directPayload(options as [String: Any])
        }
        if direct == nil,
           let provider = (protocolConfiguration as? NETunnelProviderProtocol)?.providerConfiguration {
            direct = Self.directPayload(provider)
        }
        if let direct {
            applyDirectPayload(direct)
            NSLog("Myntra: starting the tunnel from the direct payload (\(direct.files.count) files)")
            startFromSavedState(completionHandler)
            return
        }
        let awaitSync = (options?["awaitSync"] as? NSNumber)?.boolValue ?? false
        if !awaitSync {
            startFromSavedState(completionHandler)
            return
        }
        let start: () -> Void = { [weak self] in
            guard let self else {
                return
            }
            self.startFromSavedState(completionHandler)
        }
        syncQueue.sync {
            let alreadyCommitted = committed
            committed = false
            awaitingStart = true
            pendingStartTimeout?.cancel()
            pendingStartTimeout = nil
            pendingStart = start
            if alreadyCommitted {
                launchPendingStart()
                return
            }
            let timeout = DispatchWorkItem { [weak self] in
                self?.syncTimedOut(completionHandler)
            }
            pendingStartTimeout = timeout
            syncQueue.asyncAfter(deadline: .now() + Self.syncTimeout, execute: timeout)
        }
    }

    // MARK: - Direct payload from the app

    private static func directPayload(_ raw: [String: Any]?) -> DirectPayload? {
        guard let raw,
              let sourceHome = raw["sourceHome"] as? String,
              !sourceHome.isEmpty
        else {
            return nil
        }
        let state = raw["state"] as? String
        var directories: [String] = []
        if let list = raw["directories"] as? [Any] {
            directories = list.compactMap { $0 as? String }
        }
        var files: [String: DirectFile] = [:]
        if let entries = raw["files"] as? [String: Any] {
            for (rel, value) in entries {
                guard TunnelPaths.isValidRelative(rel), let entry = value as? [String: Any] else {
                    continue
                }
                let data: Data
                if let rawData = entry["data"] as? Data {
                    data = rawData
                } else if let rawData = entry["data"] as? NSData {
                    data = rawData as Data
                } else {
                    continue
                }
                let mtime = (entry["mtime"] as? NSNumber)?.doubleValue ?? 0
                files[rel] = DirectFile(data: data, mtime: mtime)
            }
        }
        guard state != nil || !files.isEmpty else {
            return nil
        }
        return DirectPayload(
            sourceHome: sourceHome,
            state: state,
            directories: directories,
            files: files
        )
    }

    private func applyDirectPayload(_ payload: DirectPayload) {
        syncQueue.sync {
            awaitingStart = false
            committed = false
            pendingStartTimeout?.cancel()
            pendingStartTimeout = nil
            pendingStart = nil
            pendingFiles.removeAll()
            guard let home = try? AppGroup.homeDirectory().standardizedFileURL else {
                NSLog("Myntra: unable to locate the tunnel home for the direct payload")
                return
            }
            let homePath = TunnelState.normalizedPath(home.path)
            let source = TunnelState.normalizedPath(payload.sourceHome)
            let fm = FileManager.default
            setSourceHome(source)
            for rel in payload.directories where TunnelPaths.isValidRelative(rel) {
                try? fm.createDirectory(
                    at: home.appendingPathComponent(rel, isDirectory: true),
                    withIntermediateDirectories: true
                )
            }
            if let state = payload.state, !state.isEmpty {
                do {
                    try TunnelState.replace(TunnelState.rewritePaths(in: state, from: source, to: homePath))
                } catch {
                    NSLog("Myntra: unable to write the direct tunnel state: \(error)")
                }
            }
            for rel in payload.files.keys.sorted() {
                guard let file = payload.files[rel] else {
                    continue
                }
                writeDirectFile(rel: rel, data: file.data, mtime: file.mtime, home: home)
            }
            NSLog(
                "Myntra: applied the direct tunnel payload (\(payload.files.count) files, \(payload.state?.count ?? 0) state chars)"
            )
        }
    }

    private func writeDirectFile(rel: String, data: Data, mtime: Double, home: URL) {
        let fm = FileManager.default
        let url = home.appendingPathComponent(rel)
        do {
            try fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            if let attributes = try? fm.attributesOfItem(atPath: url.path),
               let existing = attributes[.modificationDate] as? Date,
               existing.timeIntervalSince1970 > mtime + 0.0005 {
                return
            }
            try data.write(to: url, options: .atomic)
            rewriteTextFile(at: url)
            if mtime > 0 {
                try? fm.setAttributes(
                    [.modificationDate: Date(timeIntervalSince1970: mtime)],
                    ofItemAtPath: url.path
                )
            }
        } catch {
            NSLog("Myntra: unable to write the direct tunnel file \(rel): \(error)")
        }
    }

    private func syncTimedOut(_ completionHandler: @escaping (Error?) -> Void) {
        guard awaitingStart else {
            return
        }
        awaitingStart = false
        committed = false
        pendingStartTimeout = nil
        let work = pendingStart
        pendingStart = nil
        NSLog("Myntra: the app sent no tunnel state in time; using the saved one")
        if let work {
            work()
        } else {
            completionHandler(PacketTunnelError.sync("The app did not send the tunnel configuration"))
        }
    }

    private func startFromSavedState(_ completionHandler: @escaping (Error?) -> Void) {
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
            completionHandler(PacketTunnelError.stage("state", error.localizedDescription))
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
        syncQueue.sync {
            pendingStartTimeout?.cancel()
            pendingStartTimeout = nil
            pendingStart = nil
            awaitingStart = false
            committed = false
            pendingFiles.removeAll()
        }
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
            let text = rewritePaths(String(decoding: payload, as: UTF8.self))
            MobileInvokeMethod(text, ResultHandler { [weak self] answer in
                completionHandler?(self?.inlineSpilled(answer) ?? answer)
            })
        case .events:
            events.take { completionHandler?($0) }
        case .detach:
            events.detach()
            completionHandler?(nil)
        case .syncReady, .syncBegin, .syncChunk, .syncCommit:
            handleSync(message, payload, reply: completionHandler)
        }
    }

    // MARK: - Syncing without the App Group container

    private func handleSync(_ message: TunnelMessage, _ payload: Data, reply: ((Data?) -> Void)?) {
        syncQueue.async { [weak self] in
            guard let self else {
                reply?(nil)
                return
            }
            switch message {
            case .syncReady:
                reply?(Self.okReply())
            case .syncBegin:
                do {
                    try self.beginSync(payload)
                    reply?(Self.okReply())
                } catch {
                    reply?(Self.failureReply(error))
                }
            case .syncChunk:
                do {
                    try self.writeChunk(payload)
                    reply?(Self.okReply())
                } catch {
                    reply?(Self.failureReply(error))
                }
            case .syncCommit:
                self.pendingFiles.removeAll()
                self.committed = true
                if self.awaitingStart {
                    self.launchPendingStart()
                }
                reply?(Self.okReply())
            default:
                reply?(nil)
            }
        }
    }

    private func launchPendingStart() {
        awaitingStart = false
        committed = false
        pendingStartTimeout?.cancel()
        pendingStartTimeout = nil
        let work = pendingStart
        pendingStart = nil
        work?()
    }

    private func beginSync(_ payload: Data) throws {
        let object = (try JSONSerialization.jsonObject(with: payload)) as? [String: Any] ?? [:]
        let fm = FileManager.default
        let home = try AppGroup.homeDirectory().standardizedFileURL
        let homePath = TunnelState.normalizedPath(home.path)
        let incomingSource = TunnelState.normalizedPath(object["sourceHome"] as? String ?? "")
        if !incomingSource.isEmpty {
            setSourceHome(incomingSource)
        }
        if let directories = object["paths"] as? [String] {
            for rel in directories where TunnelPaths.isValidRelative(rel) {
                try? fm.createDirectory(
                    at: home.appendingPathComponent(rel, isDirectory: true),
                    withIntermediateDirectories: true
                )
            }
        }
        if let state = object["state"] as? String, !state.isEmpty {
            let source = incomingSource.isEmpty ? readSourceHome() : incomingSource
            try TunnelState.replace(TunnelState.rewritePaths(in: state, from: source, to: homePath))
        }
        var files: [String: PendingFile] = [:]
        if let metas = object["files"] as? [[String: Any]] {
            for meta in metas {
                guard let rel = meta["path"] as? String, TunnelPaths.isValidRelative(rel) else {
                    continue
                }
                let size = (meta["size"] as? NSNumber)?.intValue ?? 0
                let mtime = (meta["mtime"] as? NSNumber)?.doubleValue ?? 0
                let url = home.appendingPathComponent(rel)
                try? fm.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
                if size <= 0 {
                    writeEmptyFile(url: url, mtime: mtime)
                } else {
                    files[rel] = PendingFile(size: size, mtime: mtime, url: url)
                }
            }
        }
        pendingFiles = files
    }

    private func writeChunk(_ payload: Data) throws {
        guard payload.count >= 10 else {
            throw PacketTunnelError.sync("A tunnel file chunk is too short")
        }
        let base = payload.startIndex
        let nameLength = Int(payload[base]) << 8 | Int(payload[base + 1])
        guard nameLength > 0, payload.count >= 2 + nameLength + 8 else {
            throw PacketTunnelError.sync("A tunnel file chunk header is incomplete")
        }
        let nameStart = base + 2
        let nameEnd = nameStart + nameLength
        guard let rel = String(data: payload.subdata(in: nameStart ..< nameEnd), encoding: .utf8),
              let pending = pendingFiles[rel]
        else {
            throw PacketTunnelError.sync("A tunnel file chunk names a file that was not announced")
        }
        var offset: UInt64 = 0
        for byte in payload[nameEnd ..< nameEnd + 8] {
            offset = (offset << 8) | UInt64(byte)
        }
        let data = payload.subdata(in: (nameEnd + 8) ..< payload.endIndex)
        let part = pending.url.appendingPathExtension("part")
        let fm = FileManager.default
        if offset == 0 {
            try? fm.removeItem(at: part)
            guard fm.createFile(atPath: part.path, contents: nil) else {
                throw PacketTunnelError.sync("Unable to create \(rel)")
            }
        }
        let handle = try FileHandle(forWritingTo: part)
        do {
            try handle.seek(toOffset: offset)
            try handle.write(contentsOf: data)
            try handle.close()
        } catch {
            try? handle.close()
            throw error
        }
        if Int(offset) + data.count >= pending.size {
            try finish(pending, part: part)
            pendingFiles[rel] = nil
        }
    }

    private func finish(_ pending: PendingFile, part: URL) throws {
        let fm = FileManager.default
        let destination = pending.url
        if let attributes = try? fm.attributesOfItem(atPath: destination.path),
           let existing = attributes[.modificationDate] as? Date,
           existing.timeIntervalSince1970 > pending.mtime + 0.0005
        {
            try? fm.removeItem(at: part)
            return
        }
        if fm.fileExists(atPath: destination.path) {
            try fm.removeItem(at: destination)
        }
        try fm.moveItem(at: part, to: destination)
        rewriteTextFile(at: destination)
        if pending.mtime > 0 {
            try? fm.setAttributes(
                [.modificationDate: Date(timeIntervalSince1970: pending.mtime)],
                ofItemAtPath: destination.path
            )
        }
    }

    /// Configs name files by the app's paths; inside this sandbox the synced
    /// copies sit under this tunnel's own home.
    private func rewriteTextFile(at url: URL) {
        let textExtensions: Set<String> = ["yaml", "yml", "json", "txt", "conf", "ini", "js", "dat"]
        guard textExtensions.contains(url.pathExtension.lowercased()) else {
            return
        }
        let source = readSourceHome()
        guard !source.isEmpty,
              let home = try? AppGroup.homeDirectory().standardizedFileURL.path
        else {
            return
        }
        let homePath = TunnelState.normalizedPath(home)
        guard source != homePath,
              let data = try? Data(contentsOf: url),
              let text = String(data: data, encoding: .utf8),
              text.contains(source + "/")
        else {
            return
        }
        let rewritten = TunnelState.rewritePaths(in: text, from: source, to: homePath)
        try? Data(rewritten.utf8).write(to: url, options: .atomic)
    }

    private func writeEmptyFile(url: URL, mtime: Double) {
        let fm = FileManager.default
        if let attributes = try? fm.attributesOfItem(atPath: url.path),
           let existing = attributes[.modificationDate] as? Date,
           existing.timeIntervalSince1970 > mtime + 0.0005
        {
            return
        }
        try? Data().write(to: url, options: .atomic)
        if mtime > 0 {
            try? fm.setAttributes([.modificationDate: Date(timeIntervalSince1970: mtime)], ofItemAtPath: url.path)
        }
    }

    private func setSourceHome(_ path: String) {
        pathLock.lock()
        sourceHome = path
        sourceHomeLoaded = true
        pathLock.unlock()
        if let file = try? AppGroup.tunnelSourceHomeFile() {
            try? Data(path.utf8).write(to: file, options: .atomic)
        }
    }

    private func readSourceHome() -> String {
        pathLock.lock()
        if sourceHomeLoaded {
            let value = sourceHome
            pathLock.unlock()
            return value
        }
        pathLock.unlock()
        var value = ""
        if let file = try? AppGroup.tunnelSourceHomeFile(),
           let data = try? Data(contentsOf: file)
        {
            value = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        pathLock.lock()
        if !sourceHomeLoaded {
            sourceHome = value
            sourceHomeLoaded = true
        } else {
            value = sourceHome
        }
        pathLock.unlock()
        return value
    }

    /// Rewrites paths of the app's data directory in a call to this tunnel's
    /// own home, where the synced copies live.
    private func rewritePaths(_ text: String) -> String {
        let source = readSourceHome()
        guard !source.isEmpty,
              let home = try? AppGroup.homeDirectory().standardizedFileURL.path
        else {
            return text
        }
        let homePath = TunnelState.normalizedPath(home)
        guard source != homePath, text.contains(source + "/") else {
            return text
        }
        return TunnelState.rewritePaths(in: text, from: source, to: homePath)
    }

    /// The Core spills an answer past 1 MiB into its own home; the app cannot
    /// open a file in this sandbox, so the answer travels back inline instead.
    private func inlineSpilled(_ answer: Data) -> Data {
        guard let object = try? JSONSerialization.jsonObject(with: answer) as? [String: Any],
              let path = object["file"] as? String, !path.isEmpty,
              let home = try? AppGroup.homeDirectory().standardizedFileURL
        else {
            return answer
        }
        let responses = home.appendingPathComponent("responses", isDirectory: true).standardizedFileURL.path
        let normalized = TunnelState.normalizedPath(URL(fileURLWithPath: path).standardizedFileURL.path)
        guard normalized.hasPrefix(responses + "/"),
              let data = try? Data(contentsOf: URL(fileURLWithPath: normalized))
        else {
            return answer
        }
        try? FileManager.default.removeItem(atPath: normalized)
        return data
    }

    private static func okReply() -> Data {
        Data(#"{"ok":true}"#.utf8)
    }

    private static func failureReply(_ error: Error) -> Data {
        let object: [String: Any] = ["ok": false, "error": error.localizedDescription]
        return (try? JSONSerialization.data(withJSONObject: object)) ?? Data(#"{"ok":false}"#.utf8)
    }

    // MARK: - Tunnel

    private func connect(_ settings: TunnelSettings, _ completionHandler: @escaping (Error?) -> Void) {
        setTunnelNetworkSettings(settings.network()) { [weak self] error in
            if let error {
                completionHandler(PacketTunnelError.stage("network-settings", error.localizedDescription))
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
    case sync(String)
    case stage(String, String)

    var errorDescription: String? {
        switch self {
        case let .core(message):
            return "setup: \(message)"
        case .tun:
            return "tun: The Core did not take the tunnel's interface"
        case let .sync(message):
            return "sync: \(message)"
        case let .stage(stage, message):
            return "\(stage): \(message)"
        }
    }
}
