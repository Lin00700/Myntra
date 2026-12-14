import Foundation
import Mobile

/// Hands the bytes a Core call answers with to a Swift closure.
final class ResultHandler: NSObject, MobileResultHandlerProtocol {
    private let handle: (Data) -> Void

    init(_ handle: @escaping (Data) -> Void) {
        self.handle = handle
    }

    func onResult(_ data: Data?) throws {
        handle(data ?? Data())
    }
}
