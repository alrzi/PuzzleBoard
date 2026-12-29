// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
import GRDB
import LoggingAPI
@testable import PuzzleData
@testable import PuzzlePractice
import Testing

extension AppFlowTests {
    @Test
    func `failed progress reads are reported once across the practice boundary`() async throws {
        // Given
        let logger = FlowTestLogger()
        let database = try DatabaseQueue()
        let storage = TrainingProgress(logger: logger, database: database, widget: .disabled)
        let plan = try DefaultTrainingPlan(puzzleCatalog: makePuzzleCatalog(), progress: TrainingProgress.inMemory())
        let puzzle = try #require(try await plan.next(in: .chess))
        let operations = PracticeProgressOperations(
            logger: logger,
            puzzle: puzzle,
            manager: PracticeProgressManager(storage: storage),
        )

        // When
        await #expect(throws: LoggedError.self) {
            try await operations.solvedCount(on: .now, calendar: .current)
        }

        // Then
        #expect(logger.entries.map(\.event.description) == ["completion_counts_failed"])
        #expect(logger.entries.first?.traceID != nil)
    }

    @Test
    func `each failed hint produces one storage error with a distinct trace and safe action`() async throws {
        // Given
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        let logger = FlowTestLogger()
        let storage = TrainingProgress(logger: logger, database: database, widget: .disabled)
        let plan = try DefaultTrainingPlan(puzzleCatalog: makePuzzleCatalog(), progress: storage)
        let puzzle = try #require(try await plan.next(in: .chess))
        let journal = PracticeJournal(progress: PracticeProgressManager(storage: storage), logger: logger)
        journal.start(puzzle, difficulty: .standard, replay: false)
        await journal.flush()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TRIGGER reject_hint BEFORE INSERT ON training_event WHEN NEW.kind = 'hint'
            BEGIN SELECT RAISE(ABORT, 'private detail'); END
            """)
        }

        // When
        journal.record(.hint(number: 731))
        journal.record(.hint(number: 732))
        await journal.flush()

        // Then
        let entries = logger.entries
        #expect(entries.map(\.event.description) == ["event_insert_failed", "event_insert_failed"])
        #expect(Set(entries.compactMap(\.traceID)).count == 2)
        for entry in entries {
            #expect(entry.module.description == "puzzle_data")
            var fields: [String: String] = [:]
            for (key, value) in entry.parameters {
                if case let .category(category) = value {
                    fields[key.description] = category.description
                }
            }
            #expect(entry.parameters.count == 2)
            #expect(fields == ["action": "hint", "reason": "sqlite_constraint"])
        }
    }

    @Test
    func `a rejected attempt date is reported once before any database write`() async throws {
        // Given
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        let logger = FlowTestLogger()
        let storage = TrainingProgress(logger: logger, database: database, widget: .disabled)
        let plan = try DefaultTrainingPlan(puzzleCatalog: makePuzzleCatalog(), progress: storage)
        let puzzle = try #require(try await plan.next(in: .chess))
        let operations = PracticeProgressOperations(
            logger: logger,
            puzzle: puzzle,
            manager: PracticeProgressManager(storage: storage),
        )
        let result = TrainingAttemptResult(
            outcome: .independent,
            mistakeCount: 0,
            date: Date(timeIntervalSince1970: .nan),
        )

        // When
        await #expect(throws: TrainingProgressError.self) {
            try await operations.submit(result: result)
        }

        // Then
        #expect(logger.entries.map(\.event.description) == ["invalid_attempt_date"])
        #expect(logger.entries.first?.traceID != nil)
    }
}
