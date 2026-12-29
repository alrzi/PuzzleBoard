// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingSeriesPreferences {
    func lastStartedSeries(in discipline: Discipline) -> TrainingSeries?
    func saveLastStartedSeries(_ series: TrainingSeries)
}
