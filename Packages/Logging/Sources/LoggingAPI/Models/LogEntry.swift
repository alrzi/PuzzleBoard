// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct LogEntry: Sendable {
    public let timestamp = Date()
    public let traceID: UUID?
    public let module: StaticString
    public let event: StaticString
    public let parameters: [(key: StaticString, value: LogValue)]
    public let file: StaticString
    public let function: StaticString
    public let line: UInt
}
