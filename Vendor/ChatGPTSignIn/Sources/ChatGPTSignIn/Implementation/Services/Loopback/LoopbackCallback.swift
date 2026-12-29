import ChatGPTSignInAPI
import Foundation
import Network
import Synchronization

final class LoopbackCallback {
    private let expectedState: String

    init(state: String) {
        expectedState = state
    }

    func receive(
        timeout: Duration,
        onRedirectReady: (URL) async throws -> Void,
    ) async throws -> (redirect: URL, query: [URLQueryItem]) {
        try Task.checkCancellation()
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = ChatGPTSignInEndpoints.loopbackEndpoint
        guard let listener = try? NWListener(using: parameters) else {
            throw ChatGPTSignInError.callbackFailed
        }
        let (events, continuation) = AsyncThrowingStream<Event, Error>.makeStream()
        let queue = DispatchQueue(label: "ChatGPTSignIn.LoopbackCallback", qos: .userInitiated)
        let connections = Connections(queue: queue, expectedState: expectedState, continuation: continuation)
        listener.stateUpdateHandler = { state in
            switch state {
            case .ready:
                if let port = listener.port {
                    continuation.yield(.ready(port.rawValue))
                }
                else {
                    continuation.finish(throwing: ChatGPTSignInError.callbackFailed)
                }

            case .failed:
                continuation.finish(throwing: ChatGPTSignInError.callbackFailed)

            case .cancelled:
                continuation.finish()

            default:
                break
            }
        }
        listener.newConnectionHandler = connections.accept
        let timeoutTask = Task {
            do {
                try await Task.sleep(for: timeout)
                continuation.finish(throwing: ChatGPTSignInError.callbackFailed)
            }
            catch {}
        }
        defer {
            timeoutTask.cancel()
            connections.close()
            listener.stateUpdateHandler = nil
            listener.newConnectionHandler = nil
            listener.cancel()
            continuation.finish()
        }
        listener.start(queue: queue)

        var redirect: URL?
        for try await event in events {
            try Task.checkCancellation()
            switch event {
            case let .ready(port):
                guard let url = ChatGPTSignInEndpoints.loopbackURL(port: port) else {
                    throw ChatGPTSignInError.callbackFailed
                }
                redirect = url
                try await onRedirectReady(url)

            case let .callback(query):
                if let redirect {
                    return (redirect, query)
                }
            }
        }
        try Task.checkCancellation()
        throw ChatGPTSignInError.callbackFailed
    }

    private enum Event {
        case ready(UInt16)
        case callback([URLQueryItem])
    }

    private final class Connections: Sendable {
        private let queue: DispatchQueue
        private let expectedState: String
        private let continuation: AsyncThrowingStream<Event, Error>.Continuation
        /// A nil registry rejects connections delivered during shutdown.
        private let active = Mutex<[ObjectIdentifier: AcceptedConnection]?>([:])

        var accept: @Sendable (NWConnection) -> Void {
            { [self] connection in
                let id = ObjectIdentifier(connection)
                let accepted = AcceptedConnection(
                    connection: connection,
                    queue: queue,
                    expectedState: expectedState,
                    continuation: continuation,
                ) { [weak self] in self?.remove(id) }
                let started = active.withLock { connections in
                    guard connections != nil else {
                        return false
                    }
                    connections?[id] = accepted
                    accepted.start()
                    return true
                }
                if !started {
                    accepted.cancel()
                }
            }
        }

        init(
            queue: DispatchQueue,
            expectedState: String,
            continuation: AsyncThrowingStream<Event, Error>.Continuation,
        ) {
            self.queue = queue
            self.expectedState = expectedState
            self.continuation = continuation
        }

        func close() {
            let connections = active.withLock { connections in
                let snapshot = connections
                connections = nil
                return snapshot
            }
            connections?.values.forEach { $0.cancel() }
        }

        private func remove(_ id: ObjectIdentifier) {
            active.withLock { connections in
                _ = connections?.removeValue(forKey: id)
            }
        }
    }

    private final class AcceptedConnection: Sendable {
        private let connection: NWConnection
        private let queue: DispatchQueue
        private let expectedState: String
        private let continuation: AsyncThrowingStream<Event, Error>.Continuation
        private let onClose: @Sendable () -> Void

        init(
            connection: NWConnection,
            queue: DispatchQueue,
            expectedState: String,
            continuation: AsyncThrowingStream<Event, Error>.Continuation,
            onClose: @escaping @Sendable () -> Void,
        ) {
            self.connection = connection
            self.queue = queue
            self.expectedState = expectedState
            self.continuation = continuation
            self.onClose = onClose
        }

        func start() {
            connection.start(queue: queue)
            read()
        }

        func cancel() {
            connection.cancel()
            onClose()
        }

        private func read(buffered: Data = Data()) {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [self] bytes, _, complete, error in
                let request = buffered + (bytes ?? Data())
                guard error == nil, request.count <= 16384 else {
                    cancel()
                    return
                }
                guard let end = request.range(of: Data("\r\n".utf8)) else {
                    if complete {
                        cancel()
                    }
                    else {
                        read(buffered: request)
                    }
                    return
                }
                let reply = LoopbackHTTPReply(requestLine: request[..<end.lowerBound], expectedState: expectedState)
                connection.send(content: reply.data, completion: .contentProcessed { [self] _ in
                    cancel()
                    if let query = reply.query {
                        continuation.yield(.callback(query))
                    }
                })
            }
        }
    }
}
