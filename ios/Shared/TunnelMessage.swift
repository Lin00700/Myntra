import Foundation

/// A request the app sends its tunnel as a provider message: one byte names
/// it, and a Core call follows an invoke.
enum TunnelMessage: UInt8 {
    case invoke = 1
    case events = 2
    case detach = 3
    case syncReady = 4
    case syncBegin = 5
    case syncChunk = 6
    case syncCommit = 7

    func encode(_ payload: Data = Data()) -> Data {
        var data = Data([rawValue])
        data.append(payload)
        return data
    }

    static func decode(_ data: Data) -> (TunnelMessage, Data)? {
        guard let first = data.first, let message = TunnelMessage(rawValue: first) else {
            return nil
        }
        return (message, Data(data.dropFirst()))
    }
}

/// Core events travel in one reply as frames, each a big-endian length and then the event.
enum EventFrames {
    static func pack(_ frames: [Data]) -> Data {
        var data = Data(capacity: frames.reduce(0) { $0 + 4 + $1.count })
        for frame in frames {
            var length = UInt32(frame.count).bigEndian
            withUnsafeBytes(of: &length) { data.append(contentsOf: $0) }
            data.append(frame)
        }
        return data
    }

    static func unpack(_ data: Data) -> [Data] {
        var frames: [Data] = []
        var offset = data.startIndex
        while data.endIndex - offset >= 4 {
            let length = data[offset ..< offset + 4].reduce(0) { $0 << 8 | Int($1) }
            let start = offset + 4
            guard data.endIndex - start >= length else {
                break
            }
            frames.append(data[start ..< start + length])
            offset = start + length
        }
        return frames
    }
}
