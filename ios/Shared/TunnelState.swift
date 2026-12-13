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
