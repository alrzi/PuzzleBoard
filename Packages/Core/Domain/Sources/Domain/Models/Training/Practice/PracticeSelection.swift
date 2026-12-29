// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct PracticeSelection: Sendable {
    public enum Preparation: Sendable {
        case solved
        case skipped(TrainingAttemptResult?)
    }

    private var firstSolution: TrainingAttemptResult?
    let runID: TrainingSeriesRun.ID?
    public let discipline: Discipline
    public private(set) var difficulty: TrainingDifficulty
    public private(set) var theme: TrainingTheme?

    init(mode: PracticeMode) {
        switch mode {
        case let .single(discipline, difficulty, theme):
            self.discipline = discipline
            self.difficulty = difficulty
            self.theme = theme
            runID = nil

        case let .series(run):
            discipline = run.series.discipline
            difficulty = run.series.difficulty
            theme = run.currentTheme
            runID = run.id
        }
    }

    public func mode(in current: [Discipline: TrainingSeriesRun]) -> PracticeMode {
        if let run = run(in: current) {
            return .series(run)
        }
        return .single(discipline: discipline, difficulty: difficulty, theme: theme)
    }

    public func run(in current: [Discipline: TrainingSeriesRun]) -> TrainingSeriesRun? {
        guard let runID, let active = current[discipline], active.id == runID else {
            return nil
        }
        return active
    }

    public mutating func solved(_ result: TrainingAttemptResult) -> TrainingAttemptResult? {
        guard firstSolution == nil else {
            return nil
        }
        firstSolution = result
        return result
    }

    public func preparation(
        for action: PracticePuzzleAction,
        session: PuzzleSession,
        run: TrainingSeriesRun?,
    ) -> Preparation? {
        guard action != .harder || run?.canIncrease != false else {
            return nil
        }
        if session.hasSolved {
            return .solved
        }
        guard action != .next else {
            return nil
        }
        let skip = TrainingAttemptResult(outcome: .skipped, mistakeCount: session.mistakeCount, date: .now)
        return .skipped(firstSolution == nil ? skip : nil)
    }

    mutating func advance(
        _ action: PracticePuzzleAction,
        puzzle: Puzzle,
        mistakes: Int,
        in current: [Discipline: TrainingSeriesRun],
    ) -> TrainingSeriesRun? {
        defer { firstSolution = nil }
        guard var run = run(in: current) else {
            difficulty = action == .harder ? .harder : .standard
            if action != .next {
                theme = nil
            }
            return nil
        }
        if action == .harder {
            run.increaseDifficulty(replacing: puzzle)
        }
        else {
            run.advance(
                puzzle,
                outcome: firstSolution?.outcome ?? .skipped,
                mistakes: firstSolution?.mistakeCount ?? mistakes,
            )
        }
        difficulty = run.series.difficulty
        theme = run.currentTheme
        return run
    }
}
