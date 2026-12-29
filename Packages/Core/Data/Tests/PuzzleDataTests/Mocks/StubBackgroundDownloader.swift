// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BackgroundDownloads
import Synchronization

final class StubBackgroundDownloader: BackgroundDownloading {
    private let started = Mutex<[Int]>([])
    private let running: Mutex<Set<Int>>
    private let pausedTransfers = Mutex(false)
    private let stops = Mutex(0)
    private let existing: [Int: Int64]
    private let output: AsyncStream<BackgroundDownloadEvent>.Continuation

    let events: AsyncStream<BackgroundDownloadEvent>

    var requests: [Int] {
        started.withLock { $0 }
    }

    var isPaused: Bool {
        pausedTransfers.withLock { $0 }
    }

    var cancellationCount: Int {
        stops.withLock { $0 }
    }

    init(existing: [Int: Int64]) {
        running = Mutex(Set(existing.keys))
        self.existing = existing
        (events, output) = AsyncStream.makeStream()
    }

    deinit {
        output.finish()
    }

    func synchronizeTransfers(paused: Bool) async -> [Int: Int64] {
        pausedTransfers.withLock { $0 = paused }
        return running.withLock { indices in
            Dictionary(uniqueKeysWithValues: indices.map { ($0, existing[$0] ?? 0) })
        }
    }

    func download(_ index: Int) {
        started.withLock { $0.append(index) }
        _ = running.withLock { $0.insert(index) }
    }

    func cancelAll() async {
        stops.withLock { $0 += 1 }
        let pending = running.withLock { $0 }
        for index in pending {
            emit(.failed(index: index))
        }
    }

    func observeListenerCancellation() -> AsyncStream<Bool> {
        AsyncStream { continuation in
            output.onTermination = { reason in
                if case .cancelled = reason {
                    continuation.yield(true)
                }
                continuation.finish()
            }
        }
    }

    func emit(_ event: BackgroundDownloadEvent) {
        switch event {
        case let .completed(index), let .failed(index): _ = running.withLock { $0.remove(index) }
        case .finishedBackgroundEvents, .progress: break
        }
        output.yield(event)
    }
}
