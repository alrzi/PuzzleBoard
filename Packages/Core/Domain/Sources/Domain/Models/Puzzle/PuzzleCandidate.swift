// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct PuzzleCandidate: Equatable, Sendable {
    public let id: Puzzle.ID
    public let rating: Int
    public let theme: TrainingTheme

    public init(id: Puzzle.ID, rating: Int, theme: TrainingTheme) {
        self.id = id
        self.rating = rating
        self.theme = theme
    }
}
