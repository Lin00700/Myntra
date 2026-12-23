import Foundation

/// The container the app shares with its tunnel: the app's data directory,
/// which holds the profiles and the Core's files, and the state a tunnel starts from.
///
/// A build signed without the App Group entitlement has no shared container.
/// It falls back to this process's own Application Support directory and moves
/// the tunnel state and the files it reads across with provider messages.
enum AppGroup {
    static let identifier = Bundle.main.object(forInfoDictionaryKey: "MyntraAppGroup") as? String ?? ""

    static var container: URL? {
        guard !identifier.isEmpty else {
            return nil
        }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier)
    }

    /// Whether this build has the shared App Group container.
    static var isShared: Bool {
        container != nil
    }

    static func homeDirectory() throws -> URL {
        let home: URL
        if let container {
            home = container.appendingPathComponent("Library/Application Support", isDirectory: true)
        } else {
            guard let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
                throw AppGroupError.unavailable(identifier)
            }
            home = directory
        }
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        return home
    }

    static func tunnelStateFile() throws -> URL {
        if let container {
            return container.appendingPathComponent("Library/tunnel-state.json")
        }
        let library = try fallbackLibraryDirectory()
        return library.appendingPathComponent("tunnel-state.json")
    }

    /// Beside the tunnel state in the app's own sandbox; holds the path of the
    /// app's data directory so the tunnel can rewrite paths it is handed.
    static func tunnelSourceHomeFile() throws -> URL {
        if let container {
            return container.appendingPathComponent("Library/tunnel-source-home.txt")
        }
        let library = try fallbackLibraryDirectory()
        return library.appendingPathComponent("tunnel-source-home.txt")
    }

    private static func fallbackLibraryDirectory() throws -> URL {
        guard let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppGroupError.unavailable(identifier)
        }
        let library = support.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: library, withIntermediateDirectories: true)
        return library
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
