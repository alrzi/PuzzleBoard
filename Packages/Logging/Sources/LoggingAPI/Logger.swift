// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol Logger: Sendable {
    func write(_ entry: LogEntry)
}

public extension Logger {
    func trace<Result>(_ operation: () throws -> Result) rethrows -> Result {
        try LogTrace.$traceID.withValue(UUID(), operation: operation)
    }

    func trace<Result>(
        _ operation: () async throws -> Result,
    ) async rethrows -> Result {
        try await LogTrace.$traceID.withValue(UUID(), operation: operation)
    }

    func error(
        _ event: some LogEvent,
        file: StaticString = #fileID,
        function: StaticString = #function,
        line: UInt = #line,
    ) {
        write(LogEntry(
            traceID: LogTrace.traceID,
            module: type(of: event).module,
            event: event.name,
            parameters: event.parameters,
            file: file,
            function: function,
            line: line,
        ))
    }
}
