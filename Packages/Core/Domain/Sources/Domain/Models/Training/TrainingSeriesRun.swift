// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct TrainingSeriesRun: Identifiable, Sendable {
    public struct SeriesEntry: Sendable {
        public let puzzle: Puzzle
        public let outcome: TrainingOutcome
        public let mistakes: Int

        public var needsReview: Bool {
            outcome != .independent || mistakes > 0
        }
    }

    private var review: [Puzzle] = []
    private var replacement: Puzzle?
    public let id = UUID()
    public private(set) var series: TrainingSeries
    public private(set) var entries: [SeriesEntry] = []

    public var isReview: Bool {
        !review.isEmpty
    }

    public var length: Int {
        isReview ? review.count : series.length
    }

    public var isFinished: Bool {
        entries.count >= length
    }

    public var canIncrease: Bool {
        !isFinished && !isReview && series.difficulty != .harder
    }

    public var currentTheme: TrainingTheme {
        reviewPuzzle?.theme ?? series.themes[entries.count % series.themes.count]
    }

    var reviewPuzzle: Puzzle? {
        guard isReview, !isFinished else {
            return nil
        }
        return review[entries.count]
    }

    public init(series: TrainingSeries) {
        self.series = series
    }

    public func makeReview() -> Self? {
        guard isFinished else {
            return nil
        }
        let puzzles = entries.filter(\.needsReview).map(\.puzzle)
        guard !puzzles.isEmpty else {
            return nil
        }
        var run = Self(series: series)
        run.review = puzzles
        return run
    }

    public mutating func advance(_ puzzle: Puzzle, outcome: TrainingOutcome, mistakes: Int) {
        guard !isFinished, puzzle.discipline == series.discipline, puzzle.theme == currentTheme,
              !entries.contains(where: { $0.puzzle.id == puzzle.id })
        else {
            return
        }
        entries.append(SeriesEntry(puzzle: puzzle, outcome: outcome, mistakes: mistakes))
        replacement = nil
    }

    public mutating func increaseDifficulty(replacing puzzle: Puzzle) {
        guard canIncrease, puzzle.discipline == series.discipline, puzzle.theme == currentTheme else {
            return
        }
        series.increaseDifficulty()
        replacement = puzzle
    }

    func recommendation(after attempts: [TrainingAttempt], completed: Set<Puzzle.ID>) -> TrainingSeriesRecommendation {
        TrainingSeriesRecommendation(
            series: series,
            theme: currentTheme,
            taken: Set(entries.map(\.puzzle.id)),
            replacement: replacement,
            attempts: attempts,
            completed: completed,
        )
    }
}
