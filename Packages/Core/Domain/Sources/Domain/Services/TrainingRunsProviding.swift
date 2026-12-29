// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingRunsProviding {
    var current: [Discipline: TrainingSeriesRun] { get }
}
