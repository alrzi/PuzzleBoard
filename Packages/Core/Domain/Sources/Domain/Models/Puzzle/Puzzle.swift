// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct Puzzle: Identifiable, Sendable {
    public let id: String
    public let discipline: Discipline
    public let difficulty: Int
    public let whiteToMove: Bool
    public let objective: PuzzleObjective
    public let theme: TrainingTheme
    let initialPosition: PuzzlePosition
    let solution: [PuzzleMove]

    var pieces: [Square: Piece] {
        initialPosition.pieces
    }

    public init(
        id: ID,
        discipline: Discipline,
        difficulty: Int,
        whiteToMove: Bool,
        position: PuzzlePosition,
        solution: [PuzzleMove],
        objective: PuzzleObjective,
        theme: TrainingTheme,
    ) {
        self.id = id
        self.discipline = discipline
        self.difficulty = difficulty
        self.whiteToMove = whiteToMove
        initialPosition = position
        self.solution = solution
        self.objective = objective
        self.theme = theme
    }
}
