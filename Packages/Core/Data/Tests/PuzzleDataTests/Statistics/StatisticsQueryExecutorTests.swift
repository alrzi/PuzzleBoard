// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import GRDB
@testable import PuzzleData
import Testing

@Suite("Statistics query limits")
struct StatisticsQueryExecutorTests {
    @Test
    func `an extra group rejects the whole report instead of returning incomplete statistics`() async throws {
        // Given
        let database = try makeInMemoryTrainingDatabase()
        try await database.write { db in
            try db.execute(sql: """
            WITH RECURSIVE ratings(value) AS (
                SELECT 1 UNION ALL SELECT value + 1 FROM ratings WHERE value < 367
            )
            INSERT INTO training_attempt (discipline, puzzle_id, rating, theme, outcome, occurred_at)
            SELECT 'chess', CAST(value AS TEXT), value, 'fork', 'independent', value FROM ratings
            """)
        }
        let executor = StatisticsQueryExecutor(database: database)
        let attempts = TrainingAttemptStatisticsQuery(grouping: "CAST(rating AS TEXT)")
        let start = Date(timeIntervalSince1970: 1)
        let exact = StatisticsFilter(discipline: .all, interval: DateInterval(start: start, duration: 366))
        let overflow = StatisticsFilter(discipline: .chess, interval: DateInterval(start: start, duration: 367))

        // When
        let groups = try await executor.execute(attempts, filter: exact)

        // Then
        #expect(groups.count == 366)
        await #expect(throws: StatisticsQueryExecutor.GroupLimitExceeded.self) {
            try await executor.execute(attempts, filter: overflow)
        }
    }
}
