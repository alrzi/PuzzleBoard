// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingRunsManaging: TrainingRunsProviding {
    func start(_ run: TrainingSeriesRun)
    func update(_ run: TrainingSeriesRun)
    func clear(in discipline: Discipline)
}

public extension TrainingRunsManaging {
    func beginPractice(_ mode: PracticeMode) -> PracticeSelection {
        switch mode {
        case let .single(discipline, _, _): clear(in: discipline)
        case let .series(run): start(run)
        }
        return PracticeSelection(mode: mode)
    }

    func selectAnyTheme(_ selection: inout PracticeSelection) {
        guard current[selection.discipline]?.id == selection.runID else {
            return
        }
        selection = beginPractice(.single(discipline: selection.discipline, difficulty: .standard, theme: nil))
    }

    func advance(
        _ selection: inout PracticeSelection,
        action: PracticePuzzleAction,
        puzzle: Puzzle,
        mistakes: Int,
    ) -> Bool {
        guard let run = selection.advance(action, puzzle: puzzle, mistakes: mistakes, in: current) else {
            return false
        }
        update(run)
        return run.isFinished
    }
}
