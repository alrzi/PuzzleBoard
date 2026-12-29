// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

@MainActor
package struct PracticeAvailability {
    private let manager: any TrainingSetupManaging
    private let runs: any TrainingRunsProviding

    package init(manager: any TrainingSetupManaging, runs: any TrainingRunsProviding) {
        self.manager = manager
        self.runs = runs
    }

    package func lengths(for card: PracticeExercise) async throws -> [Int] {
        let inventory = try await manager.inventory(in: card.discipline)
        return TrainingSeries.availableLengths(
            in: inventory,
            discipline: card.discipline,
            themes: [card.theme],
            difficulty: card.difficulty,
        )
    }

    package func run(in discipline: Discipline) -> TrainingSeriesRun? {
        runs.current[discipline]
    }
}
