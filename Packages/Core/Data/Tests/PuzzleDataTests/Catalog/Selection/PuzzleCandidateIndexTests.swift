// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import GRDB
@testable import PuzzleData
import Testing

@Suite("Puzzle candidates by theme and rating")
struct PuzzleCandidateIndexTests {
    @Test
    func `a theme index counts all puzzles and resolves ties in rating and ID order`() throws {
        // Given
        let index = PuzzleCandidateIndex([
            PuzzleCandidate(id: "higher", rating: 1100, theme: .fork),
            PuzzleCandidate(id: "second", rating: 1000, theme: .fork),
            PuzzleCandidate(id: "first", rating: 1000, theme: .fork),
            PuzzleCandidate(id: "lower", rating: 900, theme: .fork),
            PuzzleCandidate(id: "pin", rating: 950, theme: .pin),
        ])
        let selection = PuzzleCandidateSelection(rating: 1000, perTheme: 2, perDirection: 8)

        // When
        let forks = try index.candidates(using: selection, theme: .fork, excluding: [])
        let available = try index.candidates(using: selection, theme: nil, excluding: ["first"])

        // Then
        #expect(index.inventory.counts == [.fork: 4, .pin: 1])
        #expect(forks.map(\.id) == ["first", "second"])
        #expect(available.map(\.id) == ["second", "lower", "pin"])
        #expect(try index.candidates(using: selection, theme: .safety, excluding: []).isEmpty)
    }

    @Test
    func `chess selection continues past fully excluded batches and includes the pivot itself`() async throws {
        // Given
        let database = try DatabaseQueue()
        let excludedPuzzleIDs = Set((1...128).map { "excluded-\($0)" })
        let selection = PuzzleCandidateSelection(rating: 1000, perTheme: 2, perDirection: 8)
        let pivot = selection.pivotID(for: selection.rating, excludedCount: excludedPuzzleIDs.count)
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, themes TEXT);
            INSERT INTO puzzle VALUES (?, 'chess', 1000, 'fork'), ('later', 'chess', 1300, 'fork');
            """, arguments: [pivot])
            for puzzleID in excludedPuzzleIDs {
                try db.execute(
                    sql: "INSERT INTO puzzle VALUES (?, 'chess', 1100, 'fork')",
                    arguments: [puzzleID],
                )
            }
        }
        let sampler = AdaptiveCatalogSampler(database: database, chessSampling: .databaseOnly)

        // When
        let available = try await sampler.candidates(
            in: .chess, using: selection, theme: .fork, excluding: excludedPuzzleIDs,
        )

        // Then
        #expect(available.map(\.id) == [pivot, "later"])
    }

    @Test
    func `chess cursors and the in-memory index resolve equidistant ratings the same way`() async throws {
        // Given
        let database = try DatabaseQueue()
        let candidates = [900, 1100, 800, 1200].map { rating in
            PuzzleCandidate(id: String(rating), rating: rating, theme: .fork)
        }
        try await database.write { db in
            try db
                .execute(sql: "CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, themes TEXT)")
            for candidate in candidates {
                try db.execute(
                    sql: "INSERT INTO puzzle VALUES (?, 'chess', ?, 'fork')",
                    arguments: [candidate.id, candidate.rating],
                )
            }
        }
        let selection = PuzzleCandidateSelection(rating: 1000, perTheme: 3, perDirection: 8)
        let sampler = AdaptiveCatalogSampler(database: database, chessSampling: .databaseOnly)

        // When
        let indexed = try PuzzleCandidateIndex(candidates).candidates(
            using: selection,
            theme: .fork,
            excluding: ["800"],
        )
        let stored = try await sampler.candidates(in: .chess, using: selection, theme: .fork, excluding: ["800"])

        // Then
        #expect(stored.map(\.id) == ["900", "1100", "1200"])
        #expect(indexed == stored)
    }
}
