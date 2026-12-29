// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

final class StubSetupManager: TrainingSetupManaging {
    private var saved: [Discipline: TrainingSeries] = [:]

    private nonisolated let counts: [TrainingTheme: Int]?

    init(counts: [TrainingTheme: Int]?) {
        self.counts = counts
    }

    func inventory(in discipline: Discipline) async throws -> TrainingInventory {
        let available = counts ??
            Dictionary(uniqueKeysWithValues: TrainingTheme.available(in: discipline).map { ($0, 20) })
        return TrainingInventory(counts: available, isPartial: false)
    }

    func lastStartedSeries(in discipline: Discipline) -> TrainingSeries? {
        saved[discipline]
    }

    func saveLastStartedSeries(_ series: TrainingSeries) {
        saved[series.discipline] = series
    }
}
