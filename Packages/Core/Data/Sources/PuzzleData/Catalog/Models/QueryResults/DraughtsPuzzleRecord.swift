// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

struct DraughtsPuzzleRecord: FetchableRecord {
    private let payload: DraughtsPuzzlePayload
    private let theme: TrainingTheme

    init(row: Row) throws {
        typealias Columns = PuzzleCatalogRecord.Columns
        let puzzleID = try row.decode(Puzzle.ID.self, forColumn: Columns.id)
        let rating = try row.decode(Int.self, forColumn: Columns.rating)
        guard let json = try row.decode(String?.self, forColumn: Columns.payload),
              let themeName = try row.decode(String?.self, forColumn: DraughtsThemeRecord.Columns.theme),
              let trainingTheme = TrainingTheme(rawValue: themeName)
        else {
            throw PuzzleArchiveError.invalidPuzzle(puzzleID)
        }
        payload = try JSONCodec.decode(DraughtsPuzzlePayload.self, from: Data(json.utf8))
        guard payload.id == puzzleID, payload.difficulty == rating else {
            throw PuzzleArchiveError.invalidPuzzle(puzzleID)
        }
        theme = trainingTheme
    }

    func puzzle(in discipline: Discipline) throws -> Puzzle {
        try payload.puzzle(for: discipline, theme: theme)
    }
}
