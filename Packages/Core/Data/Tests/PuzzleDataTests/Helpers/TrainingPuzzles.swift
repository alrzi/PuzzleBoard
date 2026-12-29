// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
@testable import PuzzleData
import Testing

func trainingPuzzles(
    _ number: Int,
    in discipline: Discipline,
    puzzleCatalog: any PuzzleCatalog,
) async throws -> [Puzzle] {
    let progress = try TrainingProgress.inMemory()
    let plan = DefaultTrainingPlan(puzzleCatalog: puzzleCatalog, progress: progress)
    var puzzles: [Puzzle] = []
    for _ in 0..<number {
        let puzzle = try #require(try await plan.next(in: discipline))
        puzzles.append(puzzle)
        try await progress.record(puzzle, result: .init(outcome: .independent, mistakeCount: 0, date: .now))
    }
    return puzzles
}
