// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI

struct TestLogEvent: LogEvent {
    static let module: StaticString = "tests"
    let name: StaticString = "test_failure"
    let parameters: [(key: StaticString, value: LogValue)] = []
}
