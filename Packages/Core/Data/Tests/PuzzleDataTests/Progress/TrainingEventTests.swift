// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
import GRDB
import LoggingAPI
@testable import PuzzleData
import Testing

@Suite("Persisted training sessions")
struct TrainingEventTests {
    @Test
    func `a duplicate run keeps the caller trace and reports only a safe SQLite category`() async throws {
        // Given
        let database = try makeInMemoryTrainingDatabase()
        let logger = DataLoggerSpy()
        let storage = TrainingProgress(logger: logger, database: database, widget: .disabled)
        let manager = PracticeProgressManager(storage: storage)
        var session = TrainingSession()
        let event = session.start(puzzle(), difficulty: .standard, replay: false)
        try await manager.record(event)

        // When
        await logger.trace {
            logger.error(TestLogEvent())
            await #expect(throws: DatabaseError.self) {
                try await manager.record(event)
            }
        }

        // Then
        let entries = logger.entries
        #expect(entries.map(\.event.description) == ["test_failure", "event_insert_failed"])
        try #require(entries.count == 2)
        let trace = try #require(entries[0].traceID)
        #expect(entries[1].traceID == trace)
        #expect(entries[1].parameters.count == 2)
        let parameter = try #require(entries[1].parameters.first)
        #expect(parameter.key.description == "reason")
        guard case let .category(reason) = parameter.value else {
            Issue.record("Expected a safe SQLite category")
            return
        }
        #expect(reason.description == "sqlite_constraint")
    }

    @Test
    func `reopening retains ordered events while replays leave the daily total unchanged`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        let puzzle = puzzle()

        // When
        do {
            let database = try await ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection()
            let progress = TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled)
            try await progress.record(puzzle, result: .init(outcome: .independent, mistakeCount: 0, date: .now))
            try await writeEvents(to: progress)
        }

        let database = try await ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection()
        let progress = TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled)

        // Then
        #expect(try await progress.attempts(in: .chess).count == 1)
        try await database.read { db in
            #expect(try Int.fetchOne(db, sql: "SELECT COUNT(DISTINCT session_id) FROM training_event") == 1)
            #expect(try Int.fetchOne(db, sql: "SELECT COUNT(*) FROM training_run") == 2)
            let kinds = try String.fetchAll(db, sql: "SELECT kind FROM training_event ORDER BY sequence")
            #expect(kinds == ["started", "mistake", "hint", "reveal", "correct", "solved", "started", "skipped"])
            let moves = try String.fetchAll(db, sql: """
            SELECT origin || destination FROM training_event WHERE thinking_seconds IS NOT NULL ORDER BY sequence
            """)
            #expect(moves == ["a1b2", "a1a2"])
        }
    }

    @Test
    func `the agent sees aggregate decisions and replay statistics without raw identifiers`() async throws {
        // Given
        let database = try makeInMemoryTrainingDatabase()

        // When
        try await writeEvents(to: TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled))

        // Then
        let rows = try await report(database: database, grouping: "events")
        let row = try #require(rows.first)
        #expect(row["sessions"] as? Int == 1)
        #expect(row["runs"] as? Int == 2)
        #expect(row["replays"] as? Int == 1)
        #expect(row["decisions"] as? Int == 2)
        #expect(row["mistakes"] as? Int == 1)
        #expect(row["errorPercent"] as? Double == 50)
        #expect(row["hints"] as? Int == 1)
        #expect(row["reveals"] as? Int == 1)
        #expect(row["skipped"] as? Int == 1)
        #expect(row["solved"] as? Int == 1)
        #expect(row["meanSolveSeconds"] != nil)
        #expect(row["meanThinkingSeconds"] != nil)
        let replays = try await report(database: database, grouping: "replay")
        #expect(replays.map { $0["bucket"] as? String } == ["original", "replay"])
        #expect(replays.last?["errorPercent"] == nil)
        #expect(replays.last?["meanSolveSeconds"] == nil)
    }

    @Test
    func `every event grouping respects the discipline and time filter`() async throws {
        // Given
        let database = try makeInMemoryTrainingDatabase()
        let progress = TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled)
        try await writeEvents(to: progress)
        try await database.write { db in
            try db.execute(sql: "UPDATE training_event SET occurred_at = 10 WHERE kind = 'mistake'")
        }
        let executor = StatisticsQueryExecutor(database: database)
        for grouping in TrainingStatisticsParameters.Grouping.allCases {
            guard case let .events(expression) = grouping.source else {
                continue
            }
            let eventStatistics = TrainingEventStatisticsQuery(grouping: expression)
            let interval = DateInterval(start: Date(timeIntervalSince1970: 11), end: .now)
            let chess = StatisticsFilter(discipline: .chess, interval: interval)

            // When
            let chessGroups = try await executor.execute(eventStatistics, filter: chess)

            // Then
            #expect(chessGroups.allSatisfy { $0.mistakes == 0 })
            let russian = StatisticsFilter(discipline: .russian, interval: interval)
            let russianGroups = try await executor.execute(eventStatistics, filter: russian)
            #expect(russianGroups.isEmpty)
        }
    }

    private func report(database: DatabaseQueue, grouping: String) async throws -> [[String: Any]] {
        let model = StatisticsModel(arguments: """
        {"discipline":"all","grouping":"\(grouping)","start":"","end":""}
        """)
        let runner = StatisticsReportRunner(
            queryExecutor: StatisticsQueryExecutor(database: database),
            model: model,
            prompt: StatisticsPrompt(timeZone: .gmt),
        )
        let response = try await runner.run(
            .init(
                question: "Speed?",
                history: [],
                format: .init(componentGuide: "report-schema", charts: []),
                language: "en",
            ),
            modelSlug: "test",
        )
        guard case let .report(data) = response else {
            throw StatisticsAgentError.invalidReport
        }
        let text = try #require(String(data: data, encoding: .utf8))
        #expect(!text.contains("private-puzzle"))
        #expect(!text.contains("session_id"))
        #expect(!text.contains("run_id"))
        return try #require(JSONSerialization.jsonObject(with: data) as? [[String: Any]])
    }

    private func writeEvents(to progress: TrainingProgress) async throws {
        let puzzle = puzzle()
        var session = TrainingSession()
        var board = PuzzleSession(puzzle: puzzle)
        try await progress.record(session.start(puzzle, difficulty: .standard, replay: false))
        let path = board.expectedPath
        board.tap(path[0])
        guard case let .move(wrong) = board.play(to: Square(row: 6, column: 1), promotion: nil),
              case let .move(right) = board.play(to: path[1], promotion: nil)
        else {
            Issue.record("The test needs two moves")
            return
        }
        let actions: [TrainingEvent.Action] = [
            .move(wrong),
            .hint(number: 1),
            .reveal(number: 1),
            .move(right),
            .solved(.revealed),
        ]
        for action in actions {
            let recorded = session.record(action)
            let event = try #require(recorded)
            try await progress.record(event)
        }
        try await progress.record(session.start(puzzle, difficulty: .standard, replay: true))
        let skippedEvent = session.record(.skipped)
        let skipped = try #require(skippedEvent)
        try await progress.record(skipped)
    }

    private func puzzle() -> Puzzle {
        let origin = Square(row: 7, column: 0)
        let pieces = [
            origin: Piece(kind: .rook, isWhite: true),
            Square(row: 7, column: 4): Piece(kind: .king, isWhite: true),
            Square(row: 0, column: 4): Piece(kind: .king, isWhite: false),
        ]
        return Puzzle(
            id: "private-puzzle",
            discipline: .chess,
            difficulty: 1250,
            whiteToMove: true,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: [PuzzleMove(routes: [[origin, Square(row: 6, column: 0)]], promotion: nil)],
            objective: .completeLine,
            theme: .fork,
        )
    }
}
