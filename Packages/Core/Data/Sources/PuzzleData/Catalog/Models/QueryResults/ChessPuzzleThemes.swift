// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct ChessPuzzleThemes: Decodable, FetchableRecord {
    let id: Puzzle.ID
    let themes: String
}
