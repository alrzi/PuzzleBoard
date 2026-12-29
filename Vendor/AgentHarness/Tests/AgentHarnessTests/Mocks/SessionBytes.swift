import Foundation

final class SessionBytes: AsyncSequence {
    private let stream: AsyncStream<UInt8>

    init(_ event: String) {
        stream = Self.stream(event)
    }

    func makeAsyncIterator() -> AsyncStream<UInt8>.Iterator {
        stream.makeAsyncIterator()
    }

    static func stream(_ text: String) -> AsyncStream<UInt8> {
        AsyncStream { continuation in
            for byte in text.utf8 {
                continuation.yield(byte)
            }
            continuation.finish()
        }
    }
}
