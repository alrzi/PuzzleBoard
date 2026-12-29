// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

final class TrainingRuns: TrainingRunsManaging {
    private(set) var current: [Discipline: TrainingSeriesRun] = [:]

    nonisolated init() {}

    func start(_ run: TrainingSeriesRun) {
        current[run.series.discipline] = run
    }

    func update(_ run: TrainingSeriesRun) {
        let discipline = run.series.discipline
        guard current[discipline]?.id == run.id else {
            return
        }
        current[discipline] = run
    }

    func clear(in discipline: Discipline) {
        current[discipline] = nil
    }
}
