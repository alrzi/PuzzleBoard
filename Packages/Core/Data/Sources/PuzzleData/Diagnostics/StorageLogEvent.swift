// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB
import LoggingAPI

struct StorageLogEvent: LogEvent {
    static let module: StaticString = "puzzle_data"
    static let puzzleCatalogOpenFailed = Self("catalog_open_failed", parameters: [])
    static let progressOpenFailed = Self("progress_open_failed", parameters: [])
    static let invalidAttemptDate = Self("invalid_attempt_date", parameters: [])
    static let completionCountsFailed = Self("completion_counts_failed", parameters: [])

    let name: StaticString
    let parameters: [(key: StaticString, value: LogValue)]

    private init(_ name: StaticString, parameters: [(key: StaticString, value: LogValue)]) {
        self.name = name
        self.parameters = parameters
    }

    enum Write {
        case event(TrainingEvent.Action)
        case draft
        case attempt
    }

    static func failed(_ write: Write, error: any Error) -> Self {
        let eventName: StaticString = switch write {
        case .event: "event_insert_failed"
        case .draft: "draft_write_failed"
        case .attempt: "attempt_write_failed"
        }
        let reason: StaticString = switch (error as? DatabaseError)?.resultCode {
        case .SQLITE_CONSTRAINT: "sqlite_constraint"
        case .SQLITE_FULL: "sqlite_full"
        case .SQLITE_BUSY, .SQLITE_LOCKED: "sqlite_busy"
        case .SQLITE_READONLY: "sqlite_readonly"
        case .SQLITE_CORRUPT: "sqlite_corrupt"
        case .SQLITE_IOERR: "sqlite_io"
        case .some: "sqlite_other"
        case .none: "other"
        }
        var fields: [(key: StaticString, value: LogValue)] = [("reason", .category(reason))]
        if case let .event(action) = write {
            fields.append(("action", category(for: action)))
        }
        return Self(eventName, parameters: fields)
    }

    private static func category(for action: TrainingEvent.Action) -> LogValue {
        switch action {
        case .started: .category("started")
        case .move: .category("move")
        case .hint: .category("hint")
        case .reveal: .category("reveal")
        case .history: .category("history")
        case .selection: .category("selection")
        case .paused: .category("paused")
        case .resumed: .category("resumed")
        case .exited: .category("exited")
        case .solved: .category("solved")
        case .skipped: .category("skipped")
        }
    }
}
