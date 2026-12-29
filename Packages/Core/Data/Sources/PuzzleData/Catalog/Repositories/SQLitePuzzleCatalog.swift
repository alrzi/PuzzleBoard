// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

final class SQLitePuzzleCatalog: PuzzleCatalog, TrainingInventoryReading {
    private let database: any DatabaseReader
    private let sampler: AdaptiveCatalogSampler

    init(database: any DatabaseReader) {
        self.database = database
        sampler = AdaptiveCatalogSampler(database: database, chessSampling: .bundledIfAvailable)
    }

    func inventory(in discipline: Discipline) async throws -> TrainingInventory {
        try await sampler.inventory(in: discipline)
    }

    func puzzleCount(in discipline: Discipline) async throws -> Int {
        try await database.read { db in
            let puzzleCount = try PuzzleCatalogTotals.puzzleCount(in: discipline).fetchOne(db)
            guard let puzzleCount, puzzleCount > 0 else {
                throw PuzzleArchiveError.invalidCatalog(discipline)
            }
            return puzzleCount
        }
    }

    func missingCount(in discipline: Discipline, among puzzleIDs: Set<Puzzle.ID>) async throws -> Int {
        guard !puzzleIDs.isEmpty else {
            return 0
        }
        return try await database.read { db in
            let statement = try db.makeStatement(sql: """
            SELECT count(*)
            FROM json_each(CAST(? AS TEXT)) AS saved
            WHERE NOT EXISTS (
                SELECT 1
                FROM puzzle
                WHERE id = saved.value
                    AND discipline = ?
            )
            """)
            let batchSize = 512
            var batch: [Puzzle.ID] = []
            batch.reserveCapacity(min(puzzleIDs.count, batchSize))
            var missingPuzzleCount = 0
            for id in puzzleIDs {
                batch.append(id)
                if batch.count == batchSize {
                    missingPuzzleCount += try Self.missingCount(in: discipline, batch: batch, statement: statement)
                    batch.removeAll(keepingCapacity: true)
                }
            }
            if !batch.isEmpty {
                missingPuzzleCount += try Self.missingCount(in: discipline, batch: batch, statement: statement)
            }
            return missingPuzzleCount
        }
    }

    func puzzle(id: Puzzle.ID, in discipline: Discipline) async throws -> Puzzle? {
        try await database.read { db in
            switch discipline {
            case .chess:
                try PuzzleCatalogRecord.chessPuzzle(id: id).fetchOne(db)?.puzzle()

            case .russian, .international:
                try PuzzleCatalogRecord.draughtsPuzzle(id: id, in: discipline).fetchOne(db)?.puzzle(in: discipline)
            }
        }
    }

    func candidates(
        in discipline: Discipline,
        using selection: PuzzleCandidateSelection,
        theme: TrainingTheme?,
        excluding excludedPuzzleIDs: Set<Puzzle.ID>,
    ) async throws -> [PuzzleCandidate] {
        try await sampler.candidates(in: discipline, using: selection, theme: theme, excluding: excludedPuzzleIDs)
    }

    private static func missingCount(
        in discipline: Discipline,
        batch: [Puzzle.ID],
        statement: Statement,
    ) throws -> Int {
        try Task.checkCancellation()
        let encoded = try JSONCodec.encode(batch)
        guard let count = try Int.fetchOne(statement, arguments: [encoded, discipline.rawValue]) else {
            throw PuzzleArchiveError.invalidCatalog(discipline)
        }
        return count
    }
}
