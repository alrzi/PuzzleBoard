// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import GRDB
@testable import PuzzleData
import Testing

@Suite("Adaptive training catalog")
struct AdaptiveCatalogTests {
    @Test
    func `a gap in ratings does not hide the only easier example`() async throws {
        // Given
        let database = try DatabaseQueue()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, themes TEXT,
                fen TEXT DEFAULT '8/1k5p/p4p2/4BN2/2b5/4P3/6P1/3K4 b - - 0 41',
                moves TEXT DEFAULT 'f6e5 f5d6 b7c6 d6c4');
            CREATE INDEX puzzle_training_order ON puzzle(discipline, rating, id);
            INSERT INTO puzzle (id, discipline, rating, themes)
                VALUES ('original', 'chess', 1000, 'fork'), ('easy', 'chess', 600, 'fork');
            """)
            for rating in 1001...1012 {
                try db.execute(
                    sql: "INSERT INTO puzzle (id, discipline, rating, themes) VALUES (?, 'chess', ?, 'fork')",
                    arguments: ["fork\(rating)", rating],
                )
            }
        }
        let catalog = SQLitePuzzleCatalog(database: database)
        let plan = try DefaultTrainingPlan(puzzleCatalog: catalog, progress: TrainingProgress.inMemory())
        let original = try #require(try await catalog.puzzle(id: "original", in: .chess))

        // When
        let example = try #require(try await plan.easierExample(for: original))

        // Then
        #expect(example.id == "easy")
        #expect(try await plan.easierExample(for: example) == nil)
    }

    @Test
    func `an easier example matches the original theme without changing training history`() async throws {
        // Given
        let catalog = try testCatalog()
        let history = try TrainingProgress.inMemory()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: history)
        let selection = PuzzleCandidateSelection(rating: 1600, perTheme: 1, perDirection: 8)
        let sample = try await catalog.candidates(in: .chess, using: selection, theme: .fork, excluding: [])
        let candidate = try #require(sample.first)
        let puzzle = try #require(try await catalog.puzzle(id: candidate.id, in: .chess))

        // When
        let example = try #require(try await plan.easierExample(for: puzzle))

        // Then
        #expect(example.id != puzzle.id)
        #expect(example.theme == puzzle.theme)
        #expect(example.discipline == .chess)
        #expect(example.difficulty < puzzle.difficulty)
        #expect(try await history.attempts(in: .chess).isEmpty)
        #expect(try await history.currentPuzzleID(in: .chess) == nil)
    }

    @Test(arguments: [1, 3])
    func `draughts sampling includes rare themes and matches the playable puzzles`(limit: Int) async throws {
        // Given
        let selection = PuzzleCandidateSelection(rating: 750, perTheme: limit, perDirection: 8)
        let catalog = try testCatalog()

        // When
        let sample = try await catalog.candidates(in: .russian, using: selection, theme: nil, excluding: [])

        // Then
        #expect(Set(sample.map(\.theme)) == [.capture, .combination, .promotion, .kings, .safety])
        for candidate in sample {
            let puzzle = try #require(try await catalog.puzzle(id: candidate.id, in: .russian))
            #expect(candidate.theme == puzzle.theme)
            #expect(candidate.rating == puzzle.difficulty)
        }

        // When
        let kings = try await catalog.candidates(in: .russian, using: selection, theme: .kings, excluding: [])

        // Then
        #expect(kings.count == limit)
        #expect(kings.allSatisfy { $0.theme == .kings })
    }

    @Test
    func `chess candidates stay near the target and exclude the previous sample`() async throws {
        // Given
        let selection = PuzzleCandidateSelection(rating: 1600, perTheme: 12, perDirection: 8)
        let catalog = try testCatalog()
        let first = try await catalog.candidates(in: .chess, using: selection, theme: nil, excluding: [])
        let excluded = Set(first.map(\.id))

        // When
        let next = try await catalog.candidates(in: .chess, using: selection, theme: nil, excluding: excluded)

        // Then
        #expect(Set(first.map(\.theme)) == Set(TrainingTheme.available(in: .chess)))
        #expect(!next.isEmpty)
        #expect(next.allSatisfy { !excluded.contains($0.id) && abs($0.rating - 1600) <= 180 })
        let reopened = try testCatalog()
        let resumed = try await reopened.candidates(in: .chess, using: selection, theme: nil, excluding: excluded)
        #expect(resumed == next)
        for candidate in next.prefix(4) {
            let puzzle = try #require(try await catalog.puzzle(id: candidate.id, in: .chess))
            #expect(candidate.theme == puzzle.theme)
        }
    }

    @Test(arguments: [1, 2])
    func `a chosen chess theme expands the search up to the requested limit`(limit: Int) async throws {
        // Given
        let selection = PuzzleCandidateSelection(rating: 1000, perTheme: limit, perDirection: 8)
        let database = try DatabaseQueue()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, themes TEXT);
            CREATE INDEX puzzle_training_order ON puzzle(discipline, rating, id);
            INSERT INTO puzzle VALUES ('visitedFork', 'chess', 1010, 'fork'), ('nearFork', 'chess', 350, 'fork'),
                ('farFork', 'chess', 2400, 'fork');
            """)
            for rating in 901...1100 {
                try db.execute(
                    sql: "INSERT INTO puzzle VALUES (?, 'chess', ?, 'mate')",
                    arguments: ["mate\(rating)", rating],
                )
            }
        }
        let sampler = AdaptiveCatalogSampler(database: database, chessSampling: .databaseOnly)
        let excluded = Set((951...1050).map { Puzzle.ID("mate\($0)") }).union(["visitedFork"])

        // When
        let candidates = try await sampler.candidates(in: .chess, using: selection, theme: .fork, excluding: excluded)

        // Then
        let expected: [Puzzle.ID] = ["nearFork", "farFork"]
        #expect(candidates.map(\.id) == Array(expected.prefix(limit)))
        #expect(candidates.allSatisfy { $0.theme == .fork })
    }
}
