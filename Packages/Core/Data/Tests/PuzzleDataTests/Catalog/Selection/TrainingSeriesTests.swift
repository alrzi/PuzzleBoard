// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import GRDB
@testable import PuzzleData
import Testing

@Suite("Training by topic")
struct TrainingSeriesTests {
    @Test(arguments: [20000, 20001])
    func `chess inventory counts at most twenty thousand puzzles and marks only larger catalogs partial`(
        puzzleCount: Int,
    ) async throws {
        // Given
        let database = try DatabaseQueue()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (discipline TEXT NOT NULL, themes TEXT NOT NULL);
            INSERT INTO puzzle VALUES ('russian', 'pin');
            WITH RECURSIVE puzzles(number) AS (
                SELECT 1 UNION ALL SELECT number + 1 FROM puzzles WHERE number < ?
            )
            INSERT INTO puzzle SELECT 'chess', 'fork' FROM puzzles
            """, arguments: [puzzleCount])
        }
        let sampler = AdaptiveCatalogSampler(database: database, chessSampling: .databaseOnly)

        // When
        let inventory = try await sampler.inventory(in: .chess)

        // Then
        #expect(inventory.counts == [.fork: 20000])
        #expect(inventory.isPartial == (puzzleCount > 20000))
    }

    @Test(arguments: Discipline.allCases)
    func `all themes alternate without duplicates in a long series`(discipline: Discipline) async throws {
        // Given
        let catalog = try testCatalog()
        let plan = try DefaultTrainingPlan(puzzleCatalog: catalog, progress: TrainingProgress.inMemory())
        let themes = TrainingTheme.available(in: discipline)
        let series = try #require(TrainingSeries(
            discipline: discipline,
            themes: themes,
            length: 20,
            difficulty: .harder,
        ))

        // When
        let inventory = try await catalog.inventory(in: discipline)
        var run = TrainingSeriesRun(series: series)
        for index in 0..<series.length {
            let puzzle = try #require(try await plan.next(in: run))
            #expect(puzzle.theme == themes[index % themes.count])
            run.advance(puzzle, outcome: .independent, mistakes: 0)
        }

        // Then
        #expect(!inventory.isPartial)
        #expect(series.fits(inventory))
        #expect(Set(run.entries.map(\.puzzle.id)).count == series.length)
        #expect(try await plan.next(in: run) == nil)
        #expect(run.makeReview() == nil)
    }

    @Test
    func `review replays only the skipped assisted and incorrect positions in order`() async throws {
        // Given
        let plan = try DefaultTrainingPlan(puzzleCatalog: testCatalog(), progress: TrainingProgress.inMemory())
        let series = try #require(TrainingSeries(
            discipline: .chess,
            themes: [.fork, .pin],
            length: 5,
            difficulty: .standard,
        ))
        var run = TrainingSeriesRun(series: series)
        let outcomes: [TrainingOutcome] = [.independent, .skipped, .hinted, .independent, .revealed]
        for (index, outcome) in outcomes.enumerated() {
            let puzzle = try #require(try await plan.next(in: run))
            run.advance(puzzle, outcome: outcome, mistakes: index == 3 ? 1 : 0)
        }

        // When
        var review = try #require(run.makeReview())
        for _ in 0..<review.length {
            let puzzle = try #require(try await plan.next(in: review))
            review.advance(puzzle, outcome: .independent, mistakes: 0)
        }

        // Then
        #expect(review.isFinished)
        #expect(review.entries.map(\.puzzle.id) == run.entries.dropFirst().map(\.puzzle.id))
        #expect(review.makeReview() == nil)
    }

    @Test
    func `the starter inventory counts are actual topic counts`() async throws {
        // Given
        let catalog = try testCatalog()

        // When
        let chess = try await catalog.inventory(in: .chess)
        let russian = try await catalog.inventory(in: .russian)

        // Then
        #expect(chess.counts[.fork] == 924)
        #expect(chess.counts[.pin] == 895)
        #expect(russian.counts[.safety] == 10)
    }
}
