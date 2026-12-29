// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
@testable import StatisticsAssistant
import Testing

@MainActor
struct AgentUIPerformanceTests {
    @Test
    func `measures decoding time for text and charts`() throws {
        // Given
        let catalog = try ReplyCatalog().reports
        let point = #"{"label":"Mon","value":4}"#
        let label = #"{"type":"text","props":{"value":"Summary"}}"#
        let points = Array(repeating: point, count: 120).joined(separator: ",")
        let labels = Array(repeating: label, count: 511).joined(separator: ",")
        let line = #"{"type":"lineChart","props":{"title":"Week","values":[\#(points)]}}"#
        let column = #"{"type":"column","slots":{"content":[\#(labels)]}}"#
        for (name, root, count) in [("text", label, 200), ("line", line, 15), ("column", column, 3)] {
            let data = Data(#"{"version":1,"root":\#(root)}"#.utf8)
            let warmup = try catalog.decode(data)
            try #require(warmup.issues.isEmpty)

            // When
            var samples = [Double]()
            var issues = 0
            for _ in 0..<9 {
                let elapsed = try ContinuousClock().measure {
                    for _ in 0..<count {
                        issues += try catalog.decode(data).issues.count
                    }
                }.components
                samples.append((Double(elapsed.seconds) * 1e6 + Double(elapsed.attoseconds) / 1e12) / Double(count))
            }

            // Then
            #expect(issues == 0)
            #expect(samples.count == 9)
            #expect(samples.allSatisfy { $0.isFinite && $0 > 0 })
            print("PERF \(name) microseconds \(samples.sorted())")
        }
    }
}
