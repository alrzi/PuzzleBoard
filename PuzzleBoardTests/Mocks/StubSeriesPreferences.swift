// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

struct StubSeriesPreferences: TrainingSeriesPreferences {
    func lastStartedSeries(in _: Discipline) -> TrainingSeries? {
        nil
    }

    func saveLastStartedSeries(_: TrainingSeries) {}
}
