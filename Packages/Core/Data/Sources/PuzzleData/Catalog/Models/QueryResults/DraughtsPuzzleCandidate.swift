// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct DraughtsPuzzleCandidate: Decodable, FetchableRecord {
    let id: Puzzle.ID
    let rating: Int
    let theme: String

    var candidate: PuzzleCandidate {
        get throws {
            guard let trainingTheme = TrainingTheme(rawValue: theme) else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            return PuzzleCandidate(id: id, rating: rating, theme: trainingTheme)
        }
    }
}
