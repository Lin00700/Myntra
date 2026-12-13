import Foundation
import Mobile

/// Holds the Core's events until the app polls for them. The Core emits
/// events only while the app keeps polling, and the oldest go first past the limit.
final class EventQueue: NSObject, MobileResultHandlerProtocol {
    private static let limit = 2 << 20
    private static let wait: TimeInterval = 20
    private static let idle: TimeInterval = 60

    private let queue = DispatchQueue(label: "EventQueue")
    private var frames: [Data] = []
    private var size = 0
    private var waiter: ((Data?) -> Void)?
    private var waiterId = 0
    private var listening = false
    private var lastPoll = Date.distantPast
    private var sweep: DispatchSourceTimer?

    func onResult(_ data: Data?) throws {
        guard let data else {
            return
        }
        queue.async {
            self.append(data)
        }
    }

    func take(_ reply: @escaping (Data?) -> Void) {
        queue.async {
            self.lastPoll = Date()
            if !self.listening {
                self.listening = true
                MobileSetEventListener(self)
                self.startSweep()
            }
            self.answer(Data())
            if !self.frames.isEmpty {
                reply(self.drain())
                return
            }
            self.waiterId += 1
            let id = self.waiterId
            self.waiter = reply
            self.queue.asyncAfter(deadline: .now() + Self.wait) {
                if id == self.waiterId {
                    self.answer(Data())
                }
            }
        }
    }

    func detach() {
        queue.async {
            guard self.listening else {
                return
            }
            self.listening = false
            MobileSetEventListener(nil)
            self.sweep?.cancel()
            self.sweep = nil
            self.frames.removeAll()
            self.size = 0
            self.answer(Data())
        }
    }

    private func append(_ data: Data) {
        guard listening else {
            return
        }
        frames.append(data)
        size += data.count
        while size > Self.limit, !frames.isEmpty {
            size -= frames.removeFirst().count
        }
        if waiter != nil {
            answer(drain())
        }
    }

    private func drain() -> Data {
        let data = EventFrames.pack(frames)
        frames.removeAll()
        size = 0
        return data
    }

    private func answer(_ data: Data) {
        let reply = waiter
        waiter = nil
        reply?(data)
    }

    private func startSweep() {
        let timer = DispatchSource.makeTimerSource(queue: queue)
        timer.schedule(deadline: .now() + Self.idle, repeating: Self.idle / 2)
        timer.setEventHandler { [weak self] in
            guard let self, self.waiter == nil, Date().timeIntervalSince(self.lastPoll) > Self.idle else {
                return
            }
            self.detach()
        }
        timer.resume()
        sweep = timer
    }
}
