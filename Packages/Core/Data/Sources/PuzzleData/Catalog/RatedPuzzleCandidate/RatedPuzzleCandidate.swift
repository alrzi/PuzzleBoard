// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

protocol RatedPuzzleCandidate {
    var id: Puzzle.ID { get }
    var rating: Int { get }
}

extension PuzzleCandidate: RatedPuzzleCandidate {}
