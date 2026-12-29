// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

nonisolated struct StubTraining: TrainingSetupManaging, TrainingRunsProviding {
    let current: [Discipline: TrainingSeriesRun] = [:]
    var counts: [TrainingTheme: Int] = [:]

    func inventory(in _: Discipline) async throws -> TrainingInventory {
        TrainingInventory(counts: counts, isPartial: false)
    }

    func lastStartedSeries(in _: Discipline) -> TrainingSeries? {
        nil
    }

    func saveLastStartedSeries(_: TrainingSeries) {}
}
