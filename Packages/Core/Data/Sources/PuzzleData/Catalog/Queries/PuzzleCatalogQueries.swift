// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

extension PuzzleCatalogRecord {
    static func chessPuzzle(id: Puzzle.ID) -> QueryInterfaceRequest<ChessPuzzleRecord> {
        filter(Columns.id == id)
            .filter(Columns.discipline == Discipline.chess.rawValue)
            .select(Columns.id, Columns.rating, Columns.fen, Columns.moves, Columns.themes, as: ChessPuzzleRecord.self)
    }

    static func draughtsPuzzle(
        id: Puzzle.ID,
        in discipline: Discipline,
    ) -> QueryInterfaceRequest<DraughtsPuzzleRecord> {
        filter(Columns.id == id)
            .filter(Columns.discipline == discipline.rawValue)
            .select(Columns.id, Columns.rating, Columns.payload)
            .annotated(withOptional: draughtsTheme.select(DraughtsThemeRecord.Columns.theme))
            .asRequest(of: DraughtsPuzzleRecord.self)
    }

    static func draughtsCandidates(in discipline: Discipline) -> QueryInterfaceRequest<DraughtsPuzzleCandidate> {
        filter(Columns.discipline == discipline.rawValue)
            .select(Columns.id, Columns.rating)
            .annotated(withRequired: draughtsTheme.select(DraughtsThemeRecord.Columns.theme))
            .asRequest(of: DraughtsPuzzleCandidate.self)
    }

    static func chessThemeTags(limit: Int) -> QueryInterfaceRequest<String> {
        filter(Columns.discipline == Discipline.chess.rawValue)
            .select(Columns.themes, as: String.self)
            .limit(limit)
    }

    static func chessThemes(for puzzleIDs: [Puzzle.ID]) -> QueryInterfaceRequest<ChessPuzzleThemes> {
        filter(puzzleIDs.contains(Columns.id))
            .select(Columns.id, Columns.themes, as: ChessPuzzleThemes.self)
    }
}

extension PuzzleCatalogTotals {
    static func puzzleCount(in discipline: Discipline) -> QueryInterfaceRequest<Int> {
        let puzzles = PuzzleCatalogRecord.filter(PuzzleCatalogRecord.Columns.discipline == discipline.rawValue)
        return filter(Columns.discipline == discipline.rawValue)
            .filter(puzzles.exists())
            .select(Columns.total, as: Int.self)
    }
}
