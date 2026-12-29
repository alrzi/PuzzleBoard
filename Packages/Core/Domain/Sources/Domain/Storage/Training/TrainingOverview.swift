// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingOverview: TrainingActivity {
    func completedPuzzleIDs() async throws -> [Discipline: Set<Puzzle.ID>]
}
