// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum PracticeMode: Sendable {
    case single(discipline: Discipline, difficulty: TrainingDifficulty, theme: TrainingTheme?)
    case series(TrainingSeriesRun)
}
