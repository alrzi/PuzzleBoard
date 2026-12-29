// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct TrainingAttempt: Equatable, Sendable {
    public let puzzleID: Puzzle.ID
    public let rating: Int
    public let theme: TrainingTheme
    public let outcome: TrainingOutcome
    public let mistakeCount: Int

    var hadRepeatedMistakes: Bool {
        mistakeCount > 2
    }

    public init(
        puzzleID: Puzzle.ID,
        rating: Int,
        theme: TrainingTheme,
        outcome: TrainingOutcome,
        mistakeCount: Int,
    ) {
        self.puzzleID = puzzleID
        self.rating = rating
        self.theme = theme
        self.outcome = outcome
        self.mistakeCount = mistakeCount
    }
}
