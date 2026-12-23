import Foundation

/// The SharedState the app last synced, which the tunnel starts from. A sync
/// without setup params keeps the ones saved before it.
struct TunnelState {
    let setupParams: String
    let vpnOptions: VpnOptions
    let updateParams: String?

    private static let queue = DispatchQueue(label: "TunnelState")

    static func merge(_ json: String) -> String {
        queue.sync {
            do {
                guard let update = try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any] else {
                    return "Invalid shared state"
                }
                let file = try AppGroup.tunnelStateFile()
                var state = (try? JSONSerialization.jsonObject(with: Data(contentsOf: file))) as? [String: Any] ?? [:]
                for (key, value) in update where !(value is NSNull) {
                    state[key] = value
                }
                try FileManager.default.createDirectory(
                    at: file.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                try JSONSerialization.data(withJSONObject: state).write(to: file, options: .atomic)
                return ""
            } catch {
                return error.localizedDescription
            }
        }
    }

    /// The raw state file, for passing to a tunnel that has no shared container.
    static func raw() throws -> String {
        try queue.sync {
            let data = try Data(contentsOf: try AppGroup.tunnelStateFile())
            return String(decoding: data, as: UTF8.self)
        }
    }

    /// Replaces the whole state file, as the tunnel does when the app hands it over.
    static func replace(_ json: String) throws {
        try queue.sync {
            let file = try AppGroup.tunnelStateFile()
            try FileManager.default.createDirectory(
                at: file.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            try Data(json.utf8).write(to: file, options: .atomic)
        }
    }

    static func load() throws -> TunnelState {
        let data = try Data(contentsOf: AppGroup.tunnelStateFile())
        guard let state = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let setupParams = state["setupParams"] as? [String: Any],
              let vpnOptions = state["vpnOptions"] as? [String: Any]
        else {
            throw TunnelStateError.incomplete
        }
        return TunnelState(
            setupParams: String(decoding: try JSONSerialization.data(withJSONObject: setupParams), as: UTF8.self),
            vpnOptions: try JSONDecoder().decode(
                VpnOptions.self,
                from: JSONSerialization.data(withJSONObject: vpnOptions)
            ),
            updateParams: try (state["updateParams"] as? [String: Any]).map {
                String(decoding: try JSONSerialization.data(withJSONObject: $0), as: UTF8.self)
            }
        )
    }

    /// Everything the tunnel's Core reads from the app's data directory,
    /// packed to be sent when the build has no shared App Group container.
    ///
    /// The Core starts from `config.yaml` and the files it names by absolute
    /// path (provider caches, rule sets) plus the MITM resources it names
    /// relative to its home. Extra text, such as a config.setup payload,
    /// contributes the paths it references as well.
    static func buildSyncBundle(
        extraTexts: [String] = [],
        includeState: Bool = true
    ) throws -> TunnelSyncBundle {
        let home = try AppGroup.homeDirectory().standardizedFileURL
        let sourceHome = normalizedPath(home.path)
        let fm = FileManager.default
        let maxFileBytes = 32 << 20
        let maxTotalBytes = 64 << 20
        let maxScanCharacters = 32_000_000

        var files: [String: Data] = [:]
        var mtimes: [String: Double] = [:]
        var directories = Set<String>()
        var visited = Set<String>()
        var pendingScan: [String] = []
        var totalBytes = 0
        var stateText: String?

        func parentDirectory(of path: String) -> String {
            (path as NSString).deletingLastPathComponent
        }

        func noteReference(_ rel: String) {
            var directory = parentDirectory(of: rel)
            while !directory.isEmpty, directory != "/" {
                directories.insert(directory)
                let next = parentDirectory(of: directory)
                if next == directory {
                    break
                }
                directory = next
            }
        }

        func addFile(_ rel: String) {
            guard TunnelPaths.isValidRelative(rel), !visited.contains(rel) else {
                return
            }
            visited.insert(rel)
            let url = home.appendingPathComponent(rel)
            var isDirectory: ObjCBool = false
            guard fm.fileExists(atPath: url.path, isDirectory: &isDirectory), !isDirectory.boolValue else {
                return
            }
            guard let attributes = try? fm.attributesOfItem(atPath: url.path),
                  let size = (attributes[.size] as? NSNumber)?.intValue,
                  size <= maxFileBytes,
                  totalBytes + size <= maxTotalBytes,
                  let data = try? Data(contentsOf: url)
            else {
                NSLog("Myntra: skipped tunnel file \(rel): too large or unreadable")
                return
            }
            files[rel] = data
            mtimes[rel] = (attributes[.modificationDate] as? Date)?.timeIntervalSince1970
                ?? Date().timeIntervalSince1970
            totalBytes += data.count
            noteReference(rel)
            if !rel.hasSuffix(".mrs"),
               let text = String(data: data, encoding: .utf8),
               text.count < maxScanCharacters {
                pendingScan.append(text)
            }
        }

        if includeState, let raw = try? raw() {
            stateText = raw
            pendingScan.append(raw)
        }
        pendingScan.append(contentsOf: extraTexts)
        // The running config is the one file the tunnel always starts from.
        addFile("config.yaml")

        // MITM resources are named relative to the Core's home.
        let resources = home.appendingPathComponent("mitm/resources", isDirectory: true)
        var resourcesIsDirectory: ObjCBool = false
        if fm.fileExists(atPath: resources.path, isDirectory: &resourcesIsDirectory), resourcesIsDirectory.boolValue {
            directories.insert("mitm/resources")
            if let enumerator = fm.enumerator(at: resources, includingPropertiesForKeys: nil) {
                for case let url as URL in enumerator {
                    if let rel = TunnelPaths.relativePath(of: url.path, under: sourceHome) {
                        addFile(rel)
                    }
                }
            }
        }

        while let text = pendingScan.popLast() {
            for rel in TunnelPaths.referencedPaths(in: text, home: sourceHome) {
                noteReference(rel)
                addFile(rel)
            }
        }

        return TunnelSyncBundle(
            sourceHome: sourceHome,
            state: stateText,
            files: files,
            mtimes: mtimes,
            directories: directories.sorted()
        )
    }

    static func normalizedPath(_ path: String) -> String {
        var normalized = path
        while normalized.count > 1, normalized.hasSuffix("/") {
            normalized.removeLast()
        }
        return normalized
    }

    /// Rewrites absolute paths under `source` to `target`, both as plain text
    /// and as JSON with escaped slashes.
    static func rewritePaths(in text: String, from source: String, to target: String) -> String {
        let from = normalizedPath(source)
        let to = normalizedPath(target)
        guard !from.isEmpty, from != to, text.contains(from) else {
            return text
        }
        var result = text.replacingOccurrences(of: from + "/", with: to + "/")
        let escapedFrom = from.replacingOccurrences(of: "/", with: "\\/")
        if escapedFrom != from, result.contains(escapedFrom + "\\/") {
            let escapedTo = to.replacingOccurrences(of: "/", with: "\\/")
            result = result.replacingOccurrences(of: escapedFrom + "\\/", with: escapedTo + "\\/")
        }
        return result
    }

    /// Just the synced state, for a tunnel that already has its files.
    static func stateBundle() throws -> TunnelSyncBundle {
        let home = try AppGroup.homeDirectory().standardizedFileURL
        return TunnelSyncBundle(
            sourceHome: normalizedPath(home.path),
            state: try raw(),
            files: [:],
            mtimes: [:],
            directories: []
        )
    }

    /// Whether an invoke payload names a file under the app's data directory.
    static func referencesFiles(in payload: String) -> Bool {
        guard let home = try? AppGroup.homeDirectory() else {
            return false
        }
        return !TunnelPaths.referencedPaths(
            in: payload,
            home: normalizedPath(home.standardizedFileURL.path)
        ).isEmpty
    }
}

/// The files and state a tunnel without a shared container receives.
struct TunnelSyncBundle {
    let sourceHome: String
    let state: String?
    let files: [String: Data]
    let mtimes: [String: Double]
    let directories: [String]

    var totalBytes: Int {
        files.values.reduce(0) { $0 + $1.count }
    }
}

/// Paths inside the app's data directory, as they appear in configs and invokes.
enum TunnelPaths {
    private static let allowed: Set<Character> = Set(
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-/@%+~"
    )

    static func isValidRelative(_ path: String) -> Bool {
        guard !path.isEmpty, !path.hasPrefix("/"), !path.contains("\\") else {
            return false
        }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false)
        return parts.allSatisfy { !$0.isEmpty && $0 != "." && $0 != ".." }
    }

    /// The relative path under `home` for an absolute path, or nil when the
    /// path lies outside it.
    static func relativePath(of absolute: String, under home: String) -> String? {
        let prefix = normalized(home) + "/"
        guard absolute.hasPrefix(prefix) else {
            return nil
        }
        let rel = String(absolute.dropFirst(prefix.count))
        return isValidRelative(rel) ? rel : nil
    }

    /// Every path under `home` that `text` names.
    static func referencedPaths(in text: String, home: String) -> [String] {
        let needle = normalized(home) + "/"
        var result: [String] = []
        var seen = Set<String>()
        var searchStart = text.startIndex
        while searchStart < text.endIndex,
              let range = text.range(of: needle, range: searchStart ..< text.endIndex)
        {
            var index = range.upperBound
            let pathStart = index
            while index < text.endIndex, allowed.contains(text[index]) {
                index = text.index(after: index)
            }
            let rel = String(text[pathStart ..< index])
            if isValidRelative(rel), seen.insert(rel).inserted {
                result.append(rel)
            }
            searchStart = index > range.upperBound ? index : text.index(after: range.lowerBound)
        }
        return result
    }

    private static func normalized(_ path: String) -> String {
        var normalized = path
        while normalized.count > 1, normalized.hasSuffix("/") {
            normalized.removeLast()
        }
        return normalized
    }
}

struct VpnOptions: Decodable {
    let port: Int
    let ipv6: Bool
    let dnsHijacking: Bool
    let systemProxy: Bool
    let bypassDomain: [String]
    let stack: String
    let routeAddress: [String]?
    let mtu: Int?
    let congestionController: String?
}

enum TunnelStateError: LocalizedError {
    case incomplete

    var errorDescription: String? {
        "Open Myntra and pick a profile before connecting"
    }
}
