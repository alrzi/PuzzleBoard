// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct TrainingRunRecord: Encodable, PersistableRecord {
    static let databaseTableName = "training_run"

    let id: TrainingEvent.Run.ID
    let discipline: String
    let puzzleID: Puzzle.ID
    let rating: Int
    let theme: String
    let difficulty: String
    let isReplay: Bool

    init(run: TrainingEvent.Run) {
        id = run.id
        discipline = run.discipline.rawValue
        puzzleID = run.puzzleID
        rating = run.rating
        theme = run.theme.rawValue
        difficulty = run.difficulty.rawValue
        isReplay = run.isReplay
    }

    static func databaseUUIDEncodingStrategy(for _: String) -> DatabaseUUIDEncodingStrategy {
        .uppercaseString
    }

    enum CodingKeys: String, CodingKey {
        case id
        case discipline
        case puzzleID = "puzzle_id"
        case rating
        case theme
        case difficulty
        case isReplay = "is_replay"
    }
}
