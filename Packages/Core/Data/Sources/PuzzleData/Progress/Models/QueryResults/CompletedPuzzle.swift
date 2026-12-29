// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct CompletedPuzzle: FetchableRecord {
    let discipline: Discipline
    let puzzleID: Puzzle.ID

    init(row: Row) throws {
        discipline = try TrainingAttemptRecord.discipline(from: row)
        puzzleID = try row.decode(forColumn: TrainingAttemptRecord.Columns.puzzleID)
    }
}
