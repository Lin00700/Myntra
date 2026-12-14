import Flutter
import UIKit

/// The links iOS opens the app with. It holds those that come before
/// `takeLinks` and pushes the rest, holding again any nobody takes.
final class LinkPlugin: NSObject, FlutterPlugin, FlutterSceneLifeCycleDelegate {
    private let channel: FlutterMethodChannel
    private var pending: [String] = []
    private var taken = false

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "com.follow.clash/link", binaryMessenger: registrar.messenger())
        let plugin = LinkPlugin(channel: channel)
        registrar.addMethodCallDelegate(plugin, channel: channel)
        registrar.addSceneDelegate(plugin)
    }

    private init(channel: FlutterMethodChannel) {
        self.channel = channel
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard call.method == "takeLinks" else {
            result(FlutterMethodNotImplemented)
            return
        }
        taken = true
        result(pending)
        pending.removeAll()
    }

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions?
    ) -> Bool {
        open(connectionOptions?.urlContexts ?? [])
    }

    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) -> Bool {
        open(URLContexts)
    }

    private func open(_ contexts: Set<UIOpenURLContext>) -> Bool {
        contexts.forEach { deliver($0.url.absoluteString) }
        return !contexts.isEmpty
    }

    private func deliver(_ link: String) {
        guard taken else {
            pending.append(link)
            return
        }
        channel.invokeMethod("link", arguments: link) { [weak self] response in
            if response is FlutterError || (response as AnyObject) === FlutterMethodNotImplemented {
                self?.pending.append(link)
            }
        }
    }
}
