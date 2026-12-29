// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    final class PreviewRuns: TrainingRunsManaging {
        private(set) var current: [Discipline: TrainingSeriesRun] = [:]

        func start(_ run: TrainingSeriesRun) {
            current[run.series.discipline] = run
        }

        func update(_ run: TrainingSeriesRun) {
            if current[run.series.discipline]?.id == run.id {
                start(run)
            }
        }

        func clear(in discipline: Discipline) {
            current[discipline] = nil
        }
    }
#endif
