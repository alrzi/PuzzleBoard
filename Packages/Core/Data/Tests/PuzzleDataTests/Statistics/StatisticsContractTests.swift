// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarnessAPI
import Domain
import Foundation
import GRDB
@testable import PuzzleData
import Testing

@Suite("Agent request and reply contracts")
struct StatisticsContractTests {
    @Test
    func `function definitions reflect the accepted arguments`() async throws {
        // Given
        let model = StatisticsModel(capabilitiesReply: #"{"version":1,"root":{"type":"capabilities"}}"#)
        let runner = try StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: DatabaseQueue()),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )

        // When
        _ = try await runner.run(
            .init(
                question: "Show examples",
                history: [],
                format: .init(componentGuide: "report-schema", charts: []),
                language: "en",
            ),
            modelSlug: "test",
        )

        // Then
        let request = try #require(model.requests.first)
        let training = try #require(request.tools.first { $0.name == "read_training_statistics" })
        let schema = try JSONCodec.decode(ToolParameters.self, from: JSONCodec.encode(training.parameters))
        #expect(!schema.additionalProperties)
        #expect(Set(schema.required) == ["discipline", "grouping", "start", "end"])
        #expect(schema.properties["discipline"]?.options == TrainingStatisticsParameters.Game.allCases.map(\.rawValue))
        #expect(schema.properties["grouping"]?.options == TrainingStatisticsParameters.Grouping.allCases
            .map(\.rawValue))
        let comparison = try #require(request.tools.first { $0.name == "compare_training_periods" })
        let periods = try JSONCodec.decode(ToolParameters.self, from: JSONCodec.encode(comparison.parameters))
        #expect(Set(periods.required) == Set(schema.required).union(["split"]))
        #expect(!periods.additionalProperties)
        for tool in request.tools where tool.name == "list_capabilities" {
            let empty = try JSONCodec.decode(ToolParameters.self, from: JSONCodec.encode(tool.parameters))
            #expect(empty.properties.isEmpty && empty.required.isEmpty && !empty.additionalProperties)
        }
    }
}

private struct ToolParameters: Decodable {
    struct Field: Decodable {
        enum CodingKeys: String, CodingKey {
            case options = "enum"
        }

        let options: [String]?
    }

    let additionalProperties: Bool
    let required: [String]
    let properties: [String: Field]
}
