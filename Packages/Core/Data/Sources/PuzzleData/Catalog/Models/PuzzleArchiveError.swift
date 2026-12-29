// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

enum PuzzleArchiveError: Error {
    case invalidCatalog(Discipline)
    case invalidPuzzle(Puzzle.ID)
}
