import Flutter
import Mobile
import NetworkExtension

/// The iOS side of the Android service contract: `service` starts and stops
/// the tunnel, and `core` answers from the tunnel's Core while it runs and
/// from the app's own otherwise, telling Dart with `coreChanged` on a switch.
final class ServicePlugin: NSObject, FlutterPlugin {
    private static let prefix = "com.follow.clash"

    private let channel: FlutterMethodChannel
    private let tunnel = TunnelController()
    private let router = CoreRouter()
    private let pump: EventPump
    private var commandRevision = 0
    private var listening = false

    static func register(with registrar: FlutterPluginRegistrar) {
        LocalCore.prepare()
        let messenger = registrar.messenger()
        let channel = FlutterMethodChannel(name: "\(prefix)/service", binaryMessenger: messenger)
        let plugin = ServicePlugin(channel: channel)
        registrar.addMethodCallDelegate(plugin, channel: channel)

        let coreChannel = FlutterMethodChannel(
            name: "\(prefix)/core",
            binaryMessenger: messenger,
            codec: FlutterStandardMethodCodec.sharedInstance(),
            taskQueue: messenger.makeBackgroundTaskQueue?()
        )
        let router = plugin.router
        coreChannel.setMethodCallHandler { call, result in
            router.handle(call, result: result)
        }

        let appGroupChannel = FlutterMethodChannel(name: "\(prefix)/app_group", binaryMessenger: messenger)
        appGroupChannel.setMethodCallHandler { call, result in
            guard call.method == "homeDirectory" else {
                result(FlutterMethodNotImplemented)
                return
            }
            do {
                result(try AppGroup.homeDirectory().path)
            } catch {
                result(FlutterError(code: "APP_GROUP", message: error.localizedDescription, details: nil))
            }
        }
    }

    private init(channel: FlutterMethodChannel) {
        self.channel = channel
        pump = EventPump { data in
            channel.invokeMethod("event", arguments: FlutterStandardTypedData(bytes: data))
        }
        super.init()
        tunnel.onConnected = { [weak self] session in
            self?.useTunnel(session)
        }
        tunnel.onDisconnected = { [weak self] in
            self?.useLocalCore()
        }
        tunnel.onStopped = { [weak self] failure, detail in
            self?.notifyStopped(failure, detail: detail)
        }
        tunnel.whenLoaded { [weak self] in
            guard let self, let session = self.tunnel.session else {
                return
            }
            self.router.session = session
        }
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "init":
            tunnel.whenLoaded { [self] in
                listening = true
                LocalCore.listen { data in
                    DispatchQueue.main.async {
                        self.channel.invokeMethod("event", arguments: FlutterStandardTypedData(bytes: data))
                    }
                }
                if let session = tunnel.session {
                    pump.start(session)
                }
                result("")
            }
        case "shutdown":
            listening = false
            LocalCore.listen(nil)
            pump.stop(detaching: tunnel.session)
            result(true)
        case "getRunTime":
            tunnel.whenLoaded { [self] in
                result(tunnel.runTime)
            }
        case "syncState":
            guard let state = call.arguments as? String else {
                result("Invalid shared state")
                return
            }
            DispatchQueue.global(qos: .utility).async { [self] in
                let error = TunnelState.merge(state)
                if error.isEmpty {
                    self.tunnel.pushStateIfConnected {
                        DispatchQueue.main.async { result(error) }
                    }
                } else {
                    DispatchQueue.main.async { result(error) }
                }
            }
        case "start":
            commandRevision = call.arguments as? Int ?? commandRevision
            tunnel.start()
            result(true)
        case "stop":
            commandRevision = call.arguments as? Int ?? commandRevision
            tunnel.stop()
            result(true)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func useTunnel(_ session: NETunnelProviderSession) {
        router.session = session
        if listening {
            pump.start(session)
        }
        channel.invokeMethod("coreChanged", arguments: true)
    }

    private func useLocalCore() {
        router.session = nil
        pump.stop(detaching: nil)
        channel.invokeMethod("coreChanged", arguments: false)
    }

    private func notifyStopped(_ failure: TunnelController.Failure?, detail: String?) {
        guard !tunnel.isRunRequested else {
            return
        }
        var report: [String: Any] = ["revision": commandRevision]
        report["failure"] = failure?.rawValue
        if let detail, !detail.isEmpty {
            report["detail"] = detail
        }
        channel.invokeMethod("stopped", arguments: report)
    }
}

/// Sends a Core call to the tunnel's Core while the tunnel is up, and to the
/// app's own Core otherwise.
final class CoreRouter {
    private let lock = NSLock()
    private var current: NETunnelProviderSession?

    var session: NETunnelProviderSession? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return current
        }
        set {
            lock.lock()
            current = newValue
            lock.unlock()
        }
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == "invokeMethod" else {
            result(FlutterMethodNotImplemented)
            return
        }
        guard let data = call.arguments as? String else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Method call payload must be a string", details: nil))
            return
        }
        let method = LocalCore.method(of: data)
        let localOnly = LocalCore.answersAlways(method) || (!AppGroup.isShared && method == "ruleSet.compile")
        guard let session, !localOnly else {
            LocalCore.invoke(data, reply: result)
            return
        }
        if method == "core.init" {
            LocalCore.invoke(data) { _ in }
        }
        let sendInvoke = {
            do {
                try session.sendProviderMessage(TunnelMessage.invoke.encode(Data(data.utf8))) { [weak self] response in
                    if let response {
                        result(FlutterStandardTypedData(bytes: response))
                    } else if self?.session == nil {
                        LocalCore.invoke(data, reply: result)
                    } else {
                        result(FlutterError(code: "CORE_ERROR", message: "The tunnel did not answer", details: nil))
                    }
                }
            } catch {
                result(FlutterError(code: "CORE_ERROR", message: error.localizedDescription, details: nil))
            }
        }
        // Without a shared container the tunnel reads its copies of the files
        // the config names, so hand them over before the call that reads them.
        if !AppGroup.isShared && (method == "config.setup" || TunnelState.referencesFiles(in: data)) {
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    let bundle = try TunnelState.buildSyncBundle(extraTexts: [data])
                    let semaphore = DispatchSemaphore(value: 0)
                    TunnelSyncSender.push(bundle, to: session, waitForReady: false) { error in
                        if let error {
                            NSLog("Myntra: unable to sync files for \(method ?? "invoke"): \(error)")
                        }
                        semaphore.signal()
                    }
                    _ = semaphore.wait(timeout: .now() + 30)
                } catch {
                    NSLog("Myntra: unable to prepare files for \(method ?? "invoke"): \(error)")
                }
                DispatchQueue.main.async { sendInvoke() }
            }
        } else {
            sendInvoke()
        }
    }
}

/// The app's own Core. Its cache stays out of the App Group: the tunnel's
/// Core holds the shared one, and iOS ends a suspended app that keeps a lock
/// on a file in a shared container.
enum LocalCore {
    private static let prepared: Void = {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = support.appendingPathComponent("core", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        MobileBindCacheFile(directory.path)
    }()

    static func prepare() {
        _ = prepared
    }

    static func invoke(_ data: String, reply: @escaping (Any?) -> Void) {
        MobileInvokeMethod(data, ResultHandler { reply(FlutterStandardTypedData(bytes: $0)) })
    }

    static func listen(_ deliver: ((Data) -> Void)?) {
        MobileSetEventListener(deliver.map { ResultHandler($0) })
    }

    /// Parsing only, on paths that may be the app's temporary files, which the tunnel cannot open.
    private static let parsing: Set<String> = [
        "config.validate", "config.decrypt", "config.read",
        "profile.base", "profile.outbounds", "profile.build",
        "proxy.validate", "proxy.convert", "filter.validate",
        "shareLink.encode", "shareLink.decode", "ruleSet.dump",
    ]

    static func answersAlways(_ method: String?) -> Bool {
        method.map(parsing.contains) ?? false
    }

    static func method(of data: String) -> String? {
        guard let key = data.range(of: #""method":""#) else {
            return nil
        }
        let rest = data[key.upperBound...]
        return rest.firstIndex(of: "\"").map { String(rest[..<$0]) }
    }
}

/// Long-polls the tunnel for its Core's events, which it holds while the app asks.
final class EventPump {
    private let deliver: (Data) -> Void
    private var generation = 0

    init(deliver: @escaping (Data) -> Void) {
        self.deliver = deliver
    }

    func start(_ session: NETunnelProviderSession) {
        generation += 1
        poll(session, generation)
    }

    func stop(detaching session: NETunnelProviderSession?) {
        generation += 1
        try? session?.sendProviderMessage(TunnelMessage.detach.encode()) { _ in }
    }

    private func poll(_ session: NETunnelProviderSession, _ current: Int) {
        guard current == generation else {
            return
        }
        do {
            try session.sendProviderMessage(TunnelMessage.events.encode()) { [weak self] response in
                DispatchQueue.main.async {
                    guard let self, current == self.generation else {
                        return
                    }
                    guard let response else {
                        self.retry(session, current)
                        return
                    }
                    EventFrames.unpack(response).forEach(self.deliver)
                    self.poll(session, current)
                }
            }
        } catch {
            retry(session, current)
        }
    }

    private func retry(_ session: NETunnelProviderSession, _ current: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            self?.poll(session, current)
        }
    }
}
