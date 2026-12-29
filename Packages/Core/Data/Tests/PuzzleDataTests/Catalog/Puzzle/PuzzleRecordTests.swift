// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import GRDB
@testable import PuzzleData
import Testing

@Suite("Discipline-specific puzzle records")
struct PuzzleRecordTests {
    @Test
    func `chess only requires the chess columns and no draughts theme table`() async throws {
        // Given
        let database = try DatabaseQueue()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, fen TEXT, moves TEXT, themes TEXT);
            INSERT INTO puzzle VALUES ('mate', 'chess', 1760,
                'q3k1nr/1pp1nQpp/3p4/1P2p3/4P3/B1PP1b2/B5PP/5K2 b k - 0 17',
                'e8d7 a2e6 d7d8 f7f8', 'mate mateIn2 middlegame short');
            """)
        }
        let puzzleCatalog = SQLitePuzzleCatalog(database: database)

        // When
        let puzzle = try await puzzleCatalog.puzzle(id: "mate", in: .chess)

        // Then
        #expect(puzzle?.objective == .checkmate(moves: 2))
    }

    @Test
    func `draughts needs no chess columns and rejects missing themes or mismatched payloads`() async throws {
        // Given
        let database = try DatabaseQueue()
        try await database.write { db in
            try db.execute(sql: """
            CREATE TABLE puzzle (id TEXT PRIMARY KEY, discipline TEXT, rating INTEGER, payload TEXT);
            CREATE TABLE draughts_training_theme (id TEXT PRIMARY KEY REFERENCES puzzle(id), theme TEXT);
            INSERT INTO puzzle VALUES ('promotion', 'russian', 300,
                '{"id":"promotion","difficulty":300,"goal":"crown","whiteToMove":false,
                  "position":"........m..........m....m.m...M..M...............M......M.......","moves":[[[26,40,58,23]]]}');
            INSERT INTO draughts_training_theme VALUES ('promotion', 'promotion');
            """)
        }
        let puzzleCatalog = SQLitePuzzleCatalog(database: database)

        // When
        let puzzle = try await puzzleCatalog.puzzle(id: "promotion", in: .russian)

        // Then
        #expect(puzzle?.objective == .promotion)
        #expect(try await puzzleCatalog.puzzle(id: "promotion", in: .international) == nil)

        // When
        try await database.write { db in
            try db.execute(sql: "UPDATE puzzle SET rating = 301")
        }

        // Then
        await #expect(throws: PuzzleArchiveError.self) {
            try await puzzleCatalog.puzzle(id: "promotion", in: .russian)
        }

        // When
        try await database.write { db in
            try db.execute(sql: "UPDATE puzzle SET rating = 300; DELETE FROM draughts_training_theme")
        }

        // Then
        await #expect(throws: PuzzleArchiveError.self) {
            try await puzzleCatalog.puzzle(id: "promotion", in: .russian)
        }
    }
}
