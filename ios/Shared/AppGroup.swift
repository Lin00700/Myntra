import Foundation

/// The container the app shares with its tunnel: the app's data directory,
/// which holds the profiles and the Core's files, and the state a tunnel starts from.
enum AppGroup {
    static let identifier = Bundle.main.object(forInfoDictionaryKey: "MyntraAppGroup") as? String ?? ""

    static var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    static func homeDirectory() throws -> URL {
        guard let container else {
            throw AppGroupError.unavailable(identifier)
        }
        let home = container.appendingPathComponent("Library/Application Support", isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        return home
    }

    static func tunnelStateFile() throws -> URL {
        guard let container else {
            throw AppGroupError.unavailable(identifier)
        }
        return container.appendingPathComponent("Library/tunnel-state.json")
    }
}

enum AppGroupError: LocalizedError {
    case unavailable(String)

    var errorDescription: String? {
        switch self {
        case let .unavailable(identifier):
            return "The App Group \(identifier) is not in this build's entitlements"
        }
    }
}
