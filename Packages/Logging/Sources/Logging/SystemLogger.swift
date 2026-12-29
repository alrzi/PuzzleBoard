// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import LoggingAPI
import struct OSLog.Logger

struct SystemLogger: LoggingAPI.Logger {
    let output: Logger

    func write(_ entry: LogEntry) {
        guard let data = try? encode(entry), let message = String(data: data, encoding: .utf8) else {
            return
        }
        // Only the typed event fields and compiler-provided source location are public.
        output.error("\(message, privacy: .public)")
    }

    func encode(_ entry: LogEntry) throws -> Data {
        var parameters: [String: String] = [:]
        for (key, value) in entry.parameters {
            switch value {
            case let .category(category): parameters[key.description] = category.description
            case let .index(index): parameters[key.description] = String(index)
            }
        }
        var fields: [String: Any] = [
            "timestamp": entry.timestamp.timeIntervalSince1970,
            "module": entry.module.description,
            "event": entry.event.description,
            "parameters": parameters,
            "file": entry.file.description,
            "function": entry.function.description,
            "line": entry.line,
        ]
        fields["traceID"] = entry.traceID?.uuidString
        return try JSONSerialization.data(withJSONObject: fields, options: [.withoutEscapingSlashes])
    }
}
