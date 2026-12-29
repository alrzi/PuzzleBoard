// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    final class PreviewSetup: TrainingSetupManaging {
        private var saved: [Discipline: TrainingSeries] = [:]

        func inventory(in discipline: Discipline) async throws -> TrainingInventory {
            let counts = Dictionary(uniqueKeysWithValues: TrainingTheme.available(in: discipline).map { ($0, 20) })
            return TrainingInventory(counts: counts, isPartial: false)
        }

        func lastStartedSeries(in discipline: Discipline) -> TrainingSeries? {
            saved[discipline]
        }

        func saveLastStartedSeries(_ series: TrainingSeries) {
            saved[series.discipline] = series
        }
    }
#endif
