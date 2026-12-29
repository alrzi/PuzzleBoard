// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct TrainingDraftRecord: Codable, FetchableRecord, PersistableRecord {
    typealias Columns = CodingKeys

    static let databaseTableName = "training_draft"
    static var databaseSelection: [any SQLSelectable] {
        Columns.allCases
    }

    let discipline: String
    let puzzleID: Puzzle.ID

    enum CodingKeys: String, CodingKey, ColumnExpression, CaseIterable {
        case discipline
        case puzzleID = "puzzle_id"
    }
}
