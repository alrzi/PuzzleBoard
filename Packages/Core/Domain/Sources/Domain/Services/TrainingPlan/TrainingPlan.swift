// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingPlan {
    func easierExample(for puzzle: Puzzle) async throws -> Puzzle?
    func next(in run: TrainingSeriesRun) async throws -> Puzzle?
    func next(in discipline: Discipline, difficulty: TrainingDifficulty, theme: TrainingTheme?) async throws -> Puzzle?
}

public extension TrainingPlan {
    func next(in discipline: Discipline) async throws -> Puzzle? {
        try await next(in: discipline, difficulty: .standard, theme: nil)
    }
}
