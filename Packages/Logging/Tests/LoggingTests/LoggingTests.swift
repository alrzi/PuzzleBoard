// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import Logging
import LoggingAPI
import struct OSLog.Logger
import Testing

struct LoggingTests {
    private struct Event: LogEvent {
        static let module: StaticString = "fixture"
        let name: StaticString
        let parameters: [(key: StaticString, value: LogValue)] = [("kind", .category("sample"))]
    }

    @Test
    func `concurrent traces retain their own ID across suspension and restore the caller context`() async {
        // Given
        let logger = RecordingLogger()

        // When
        await withTaskGroup(of: Void.self) { group in
            for name: StaticString in ["first", "second"] {
                group.addTask {
                    await logger.trace {
                        logger.error(Event(name: name))
                        await Task.yield()
                        logger.error(Event(name: name))
                    }
                }
            }
        }
        logger.error(Event(name: "outside"))

        // Then
        let records = logger.entries
        #expect(records.count == 5)
        #expect(records.last?.traceID == nil)
        var ids = Set<UUID>()
        for name in ["first", "second"] {
            let matching = records.filter { $0.event.description == name }
            let traces = matching.compactMap(\.traceID)
            #expect(traces.count == 2)
            #expect(Set(traces).count == 1)
            ids.formUnion(traces)
        }
        #expect(ids.count == 2)
    }

    @Test
    func `system logger encodes a structured event with the original source location`() throws {
        // Given
        let logger = RecordingLogger()
        let system = SystemLogger(output: Logger(subsystem: "LoggingTests", category: "diagnostics"))

        // When
        logger.trace {
            let expectedLine: UInt = #line + 1
            logger.error(Event(name: "example"))
            let entry = logger.entries.first
            #expect(entry?.line == expectedLine)
            #expect(entry?.function.description == #function)
        }
        let entry = try #require(logger.entries.first)
        system.write(entry)
        let data = try system.encode(entry)

        // Then
        let record = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(record["parameters"] as? [String: String] == ["kind": "sample"])
        #expect(record["file"] as? String == "LoggingTests/LoggingTests.swift")
        #expect(record["module"] as? String == "fixture")
        #expect(record["event"] as? String == "example")
        #expect(record["traceID"] as? String == entry.traceID?.uuidString)
    }
}
