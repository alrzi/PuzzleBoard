// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

struct StubTrainingPlan: TrainingPlan {
    func easierExample(for _: Puzzle) -> Puzzle? {
        nil
    }

    func next(in run: TrainingSeriesRun) async throws -> Puzzle? {
        try await next(in: run.series.discipline, difficulty: run.series.difficulty, theme: run.currentTheme)
    }

    let result: Result<Puzzle?, CocoaError>

    func next(in _: Discipline, difficulty _: TrainingDifficulty, theme _: TrainingTheme?) async throws -> Puzzle? {
        try result.get()
    }
}
