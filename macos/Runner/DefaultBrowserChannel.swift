import Cocoa
import FlutterMacOS
import UniformTypeIdentifiers

/// The browsers installed here and which one opens links. macOS asks before it
/// lets an app change that, so `set` answers only once the person has.
enum DefaultBrowserChannel {
    private static let link = URL(string: "https://example.com")!

    static func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: "com.follow.clash/default_browser",
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { call, result in
            switch call.method {
            case "read":
                result(read())
            case "set":
                set(call.arguments as? String ?? "", result)
            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    /// Other apps claim links too, but only a browser also opens a web page.
    private static func read() -> [String: Any?] {
        let workspace = NSWorkspace.shared
        let pages = Set(workspace.urlsForApplications(toOpen: UTType.html))
        var seen = Set<String>()
        let browsers = workspace.urlsForApplications(toOpen: link).compactMap { app -> [String: String]? in
            guard pages.contains(app),
                  let id = Bundle(url: app)?.bundleIdentifier,
                  seen.insert(id).inserted
            else { return nil }
            let name = FileManager.default.displayName(atPath: app.path)
            return ["id": id, "name": name.hasSuffix(".app") ? String(name.dropLast(4)) : name]
        }
        let current = workspace.urlForApplication(toOpen: link).flatMap { Bundle(url: $0)?.bundleIdentifier }
        return ["browsers": browsers, "current": current]
    }

    private static func set(_ id: String, _ result: @escaping FlutterResult) {
        let workspace = NSWorkspace.shared
        guard let app = workspace.urlForApplication(withBundleIdentifier: id) else {
            result(FlutterError(code: "missing", message: "\(id) is not installed", details: nil))
            return
        }
        // One prompt covers https and web pages as well.
        workspace.setDefaultApplication(at: app, toOpenURLsWithScheme: "http") { error in
            DispatchQueue.main.async { result(error == nil) }
        }
    }
}
