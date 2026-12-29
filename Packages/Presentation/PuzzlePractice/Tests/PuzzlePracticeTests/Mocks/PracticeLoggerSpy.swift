// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI
import Synchronization

final nonisolated class PracticeLoggerSpy: Logger {
    private let storage = Mutex<[LogEntry]>([])

    var entries: [LogEntry] {
        storage.withLock { $0 }
    }

    func write(_ entry: LogEntry) {
        storage.withLock { $0.append(entry) }
    }
}
