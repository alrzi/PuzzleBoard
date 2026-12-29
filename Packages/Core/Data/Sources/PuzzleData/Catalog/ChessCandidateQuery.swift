// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct ChessCandidateQuery {
    private struct RatingStatements {
        let ascending: Statement
        let descending: Statement
    }

    private let selection: PuzzleCandidateSelection
    private let excludedPuzzleIDs: Set<Puzzle.ID>

    init(selection: PuzzleCandidateSelection, excluding excludedPuzzleIDs: Set<Puzzle.ID>) {
        self.selection = selection
        self.excludedPuzzleIDs = excludedPuzzleIDs
    }

    func candidates(in db: Database) throws -> [PuzzleCandidate] {
        let statements = try makeStatements(in: db)
        var seen = Set<Puzzle.ID>()
        var matches: [RatedChessPuzzle] = []
        for targetRating in selection.searchRatings {
            let arguments: StatementArguments = [
                targetRating,
                selection.pivotID(for: targetRating, excludedCount: excludedPuzzleIDs.count),
            ]
            let ascendingFull = try collect(statements.ascending, arguments: arguments, seen: &seen, into: &matches)
            let descendingFull = try collect(statements.descending, arguments: arguments, seen: &seen, into: &matches)
            if !ascendingFull, !descendingFull {
                break
            }
        }
        return try loadCandidates(in: db, for: matches)
    }

    func candidates(in db: Database, theme: TrainingTheme) throws -> [PuzzleCandidate] {
        let statements = try makeStatements(in: db)
        let rating = selection.rating
        let arguments: StatementArguments = [
            rating,
            selection.pivotID(for: rating, excludedCount: excludedPuzzleIDs.count),
        ]
        let ascending = try RatedChessPuzzle.fetchCursor(statements.ascending, arguments: arguments)
        let descending = try RatedChessPuzzle.fetchCursor(statements.descending, arguments: arguments)
        let selector = NearestRatingSelector<RatedChessPuzzle>(selection: selection, excluding: excludedPuzzleIDs)
        return try selector.select(
            nextLower: descending.next,
            nextHigher: ascending.next,
            batchSize: 64,
        ) { candidateBatch in
            try loadCandidates(in: db, for: candidateBatch).filter { $0.theme == theme }
        }
    }

    /// A repeated candidate still counts towards the scan limit for this direction.
    private func collect(
        _ statement: Statement,
        arguments: StatementArguments,
        seen: inout Set<Puzzle.ID>,
        into candidates: inout [RatedChessPuzzle],
    ) throws -> Bool {
        let cursor = try RatedChessPuzzle.fetchCursor(statement, arguments: arguments)
        var visited = 0
        while visited < selection.perDirection, let candidate = try cursor.next() {
            try Task.checkCancellation()
            guard !excludedPuzzleIDs.contains(candidate.id) else {
                continue
            }
            visited += 1
            if seen.insert(candidate.id).inserted {
                candidates.append(candidate)
            }
        }
        return visited == selection.perDirection
    }

    private func makeStatements(in db: Database) throws -> RatingStatements {
        let ascending = try db.makeStatement(sql: """
        SELECT id, rating
        FROM puzzle
        WHERE discipline = 'chess'
            AND (rating, id) >= (?, ?)
        ORDER BY rating, id
        """)
        let descending = try db.makeStatement(sql: """
        SELECT id, rating
        FROM puzzle
        WHERE discipline = 'chess'
            AND (rating, id) < (?, ?)
        ORDER BY rating DESC, id DESC
        """)
        return RatingStatements(ascending: ascending, descending: descending)
    }

    private func loadCandidates(
        in db: Database,
        for matches: [RatedChessPuzzle],
    ) throws -> [PuzzleCandidate] {
        guard !matches.isEmpty else {
            return []
        }
        // Keep the rating scan on its covering index and look up tags only for the selected IDs.
        let themeRecords = try PuzzleCatalogRecord.chessThemes(for: matches.map(\.id)).fetchAll(db)
        var themes: [Puzzle.ID: TrainingTheme] = [:]
        for record in themeRecords {
            themes[record.id] = ChessPuzzleRecord.theme(in: record.themes)
        }
        return try matches.map { candidate in
            guard let theme = themes[candidate.id] else {
                throw PuzzleArchiveError.invalidPuzzle(candidate.id)
            }
            return PuzzleCandidate(id: candidate.id, rating: candidate.rating, theme: theme)
        }
    }
}
