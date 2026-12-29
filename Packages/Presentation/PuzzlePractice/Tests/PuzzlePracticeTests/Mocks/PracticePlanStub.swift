// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

actor PracticePlanStub: TrainingPlan {
    func easierExample(for _: Puzzle) -> Puzzle? {
        nil
    }

    func next(in run: TrainingSeriesRun) async throws -> Puzzle? {
        try await next(in: run.series.discipline, difficulty: run.series.difficulty, theme: run.currentTheme)
    }

    var calls: [(discipline: Discipline, difficulty: TrainingDifficulty, theme: TrainingTheme?)] = []

    func next(
        in discipline: Discipline,
        difficulty: TrainingDifficulty,
        theme: TrainingTheme?,
    ) async throws -> Puzzle? {
        calls.append((discipline, difficulty, theme))
        if calls.count == 1 {
            throw CocoaError(.fileReadCorruptFile)
        }
        return nil
    }
}
