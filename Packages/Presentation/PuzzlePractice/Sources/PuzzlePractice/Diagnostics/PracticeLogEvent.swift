// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI

struct PracticeLogEvent: LogEvent {
    static let module: StaticString = "puzzle_practice"

    static let loadFailed = Self("load_failed", parameters: [])
    static let progressFailed = Self("progress_failed", parameters: [])

    let name: StaticString
    let parameters: [(key: StaticString, value: LogValue)]

    private init(_ name: StaticString, parameters: [(key: StaticString, value: LogValue)]) {
        self.name = name
        self.parameters = parameters
    }
}
