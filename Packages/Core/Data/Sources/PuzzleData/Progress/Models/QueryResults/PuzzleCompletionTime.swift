// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

struct PuzzleCompletionTime: FetchableRecord {
    let discipline: Discipline
    let occurredAt: Date

    init(row: Row) throws {
        discipline = try TrainingAttemptRecord.discipline(from: row)
        occurredAt = try Date(timeIntervalSince1970: row.decode(forColumn: TrainingAttemptRecord.Columns.occurredAt))
    }
}
