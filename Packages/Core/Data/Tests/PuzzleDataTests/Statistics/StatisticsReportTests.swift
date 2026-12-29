// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB
@testable import PuzzleData
import Testing

@Suite("Training statistics for the agent")
struct StatisticsReportTests {
    @Test
    func `comparison rejects an inverted interval and reads both adjacent periods`() async throws {
        // Given
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        let reader = TrainingStatisticsReader(queryExecutor: StatisticsQueryExecutor(database: database), now: Date())
        try await database.write { db in
            try db.execute(sql: """
            INSERT INTO training_attempt
                (discipline, puzzle_id, rating, theme, outcome, occurred_at, mistake_count)
            VALUES ('chess', 'before', 1050, 'fork', 'independent', 3599, 0),
                   ('chess', 'boundary', 1100, 'mate', 'skipped', 3600, 1),
                   ('chess', 'outside', 1200, 'mate', 'hinted', 7200, 1)
            """)
        }
        let start = "1970-01-01T00:00:00Z"
        let split = "1970-01-01T01:00:00Z"
        let end = "1970-01-01T02:00:00Z"

        // When
        _ = try await reader.compare(.init(discipline: .all, grouping: .total, start: split, split: start, end: end))

        // Then
        #expect(!reader.hasReadStatistics)

        // When
        let result = try await reader.compare(.init(
            discipline: .all, grouping: .total, start: start, split: split, end: end,
        ))

        // Then
        #expect(reader.hasReadStatistics)
        let object = try JSONSerialization.jsonObject(with: Data(result.utf8))
        let periods = try #require(object as? [String: [[String: Any]]])
        #expect(periods["previous"]?.first?["attempts"] as? Int == 1)
        #expect(periods["current"]?.first?["attempts"] as? Int == 1)
        #expect(periods["current"]?.first?["skipped"] as? Int == 1)
    }

    @Test
    func `the model and the example tool receive the same preference order`() async throws {
        // Given
        let reply = #"{"version":1,"root":{"type":"capabilities","props":{"examples":[]}}}"#
        let model = StatisticsModel(capabilitiesReply: reply)
        let runner = try StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: DatabaseQueue()),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )
        let kinds = ["mosaic", "comparison", "bars", "donut", "columns"]

        // When
        _ = try await runner.run(
            makeRequest("Other examples?", history: [], componentGuide: "report-schema", charts: kinds, language: "en"),
            modelSlug: "test",
        )

        // Then
        let request = try #require(model.requests.last)
        #expect(request.instructions.contains(kinds.joined(separator: ", ")))
        guard case let .tool(tool) = request.messages.last, let text = tool.content.first?.textValue else {
            Issue.record("Missing chart order for examples")
            return
        }
        let fields = try JSONDecoder().decode([String: [String]].self, from: Data(text.utf8))
        #expect(fields["charts"] == kinds)
    }

    @Test
    func `capabilities use the supplied charts and query metadata without a training database`() async throws {
        // Given
        let reply = """
        {"version":1,"root":{"type":"capabilities","props":{"examples":[
            {"chart":"line","question":"How has my accuracy changed this week?"}
        ]}}}
        """
        let model = StatisticsModel(capabilitiesReply: reply)
        let runner = try StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: DatabaseQueue()),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )

        // When
        let response = try await runner.run(
            makeRequest(
                "What charts can you show?",
                history: [],
                componentGuide: "report-schema",
                charts: ["line"],
                language: "en",
            ),
            modelSlug: "test",
        )

        // Then
        guard case let .report(data) = response else {
            throw StatisticsAgentError.invalidReport
        }
        #expect(String(data: data, encoding: .utf8) == reply)
        let request = try #require(model.requests.last)
        #expect(Set(request.tools.map(\.name)) == [
            "read_training_statistics",
            "compare_training_periods",
            "list_capabilities",
        ])
        guard case let .tool(tool) = request.messages.last, let text = tool.content.first?.textValue else {
            Issue.record("Missing capability catalog")
            return
        }
        let fields = try JSONDecoder().decode([String: [String]].self, from: Data(text.utf8))
        #expect(fields["charts"] == ["line"])
        #expect(fields["games"] == TrainingStatisticsParameters.Game.allCases.map(\.rawValue))
        #expect(fields["attempts"]?.contains("independentPercent") == true)
        #expect(fields["events"]?.contains("meanThinkingSeconds") == true)
        let groups = (fields["attemptGroupings"] ?? []) + (fields["eventGroupings"] ?? [])
        #expect(Set(groups) == Set(TrainingStatisticsParameters.Grouping.allCases.map(\.rawValue)))
        #expect(fields["eventGroupings"]?.contains("session_minutes") == true)
        #expect(!text.contains("puzzle_id"))
    }

    @Test
    func `looking up capabilities cannot authorize a personal result`() async throws {
        // Given
        let reply = #"{"version":1,"root":{"type":"answer","props":{"headline":"You solved 8"}}}"#
        let model = StatisticsModel(capabilitiesReply: reply)

        // When
        let runner = try StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: DatabaseQueue()),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )

        // Then
        await #expect(throws: StatisticsAgentError.invalidReport) {
            try await runner.run(
                makeRequest("How many?", history: [], componentGuide: "report-schema", charts: [], language: "en"),
                modelSlug: "test",
            )
        }
    }

    @Test
    func `the harness returns only aggregates for the requested game and half open interval`() async throws {
        // Given
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        try await database.write { db in
            try db.execute(sql: """
            INSERT INTO training_attempt
                (discipline, puzzle_id, rating, theme, outcome, occurred_at, mistake_count)
            VALUES ('chess', 'private1', 1050, 'fork', 'independent', 3600, 1),
                   ('chess', 'private2', 1100, 'mate', 'skipped', 7199, 2),
                   ('chess', 'private3', 1200, 'mate', 'hinted', 7200, 1),
                   ('russian', 'private4', 900, 'fork', 'revealed', 3601, 1)
            """)
        }
        let model = StatisticsModel(arguments: """
        {"discipline":"chess","grouping":"total","start":"1970-01-01T01:00:00Z","end":"1970-01-01T02:00:00Z"}
        """)
        let runner = StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: database),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )

        // When
        let response = try await runner.run(
            makeRequest("Skipped?", history: [], componentGuide: "report-schema", charts: [], language: "en"),
            modelSlug: "test",
        )

        // Then
        guard case let .report(data) = response else {
            throw StatisticsAgentError.invalidReport
        }
        let rows = try #require(JSONSerialization.jsonObject(with: data) as? [[String: Any]])
        #expect(rows.count == 1)
        let row = try #require(rows.first)
        #expect(row["attempts"] as? Int == 2)
        #expect(row["independentPercent"] as? Double == 50)
        #expect(row["skipped"] as? Int == 1)
        #expect(row["mistakes"] as? Int == 3)
        #expect(row["puzzle_id"] == nil)
        #expect(row["theme"] == nil)
    }

    @Test
    func `a follow up restores recent dialogue with correct roles and reads fresh data`() async throws {
        // Given
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        let model = StatisticsModel(arguments: #"{"discipline":"chess","grouping":"hour","start":"","end":""}"#)
        let runner = StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: database),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )
        let history = (1...10).map { StatisticsExchange(question: "Question \($0)", answer: "Result \($0)") }

        // When
        _ = try await runner.run(
            makeRequest("And chess?", history: history, componentGuide: "report-schema", charts: [], language: "en"),
            modelSlug: "test",
        )

        // Then
        #expect(model.requests.count == 2)
        let messages = try #require(model.requests.first?.messages)
        #expect(messages.count == 17)
        guard case let .user(first) = messages.first, case let .assistant(previous) = messages[15],
              case let .user(latest) = messages.last, case .tool = model.requests.last?.messages.last
        else {
            Issue.record("The conversation lost message roles or skipped the tool")
            return
        }
        #expect(first.content.first?.textValue == "Question 3")
        #expect(previous.text == "Result 10")
        #expect(latest.content.first?.textValue == "And chess?")
    }

    @Test(arguments: [nil, #"{"discipline":"all","grouping":"total","start":"bad","end":""}"#])
    func `no report without a successful read`(arguments: String?) async throws {
        // Given
        let model = StatisticsModel(arguments: arguments)
        let runner = try StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: DatabaseQueue()),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )

        // When the model claims a personal result without reading statistics
        // Then the report is rejected
        await #expect(throws: StatisticsAgentError.invalidReport) {
            try await runner.run(
                makeRequest("Best hour?", history: [], componentGuide: "report-schema", charts: [], language: "en"),
                modelSlug: "test",
            )
        }
    }

    private func makeRequest(
        _ question: String,
        history: [StatisticsExchange],
        componentGuide: String,
        charts: [String],
        language: String,
    ) -> StatisticsRequest {
        StatisticsRequest(
            question: question,
            history: history,
            format: .init(componentGuide: componentGuide, charts: charts),
            language: language,
        )
    }
}
