// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct RatedChessPuzzle: RatedPuzzleCandidate, Decodable, FetchableRecord {
    let id: Puzzle.ID
    let rating: Int
}
