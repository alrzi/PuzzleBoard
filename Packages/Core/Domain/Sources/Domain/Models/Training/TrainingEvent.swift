// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public struct TrainingEvent: Sendable {
    public struct Run: Identifiable, Sendable {
        public let id = UUID()
        public let puzzleID: Puzzle.ID
        public let discipline: Discipline
        public let theme: TrainingTheme
        public let rating: Int
        public let difficulty: TrainingDifficulty
        public let isReplay: Bool

        init(puzzle: Puzzle, difficulty: TrainingDifficulty, replay: Bool) {
            puzzleID = puzzle.id
            discipline = puzzle.discipline
            theme = puzzle.theme
            rating = puzzle.difficulty
            self.difficulty = difficulty
            isReplay = replay
        }
    }

    public struct Move: Sendable {
        public enum Result: String, Sendable {
            case correct
            case mistake
            case jump
            case replyJump
            case reply
        }

        public let number: Int
        public let from: Square
        public let to: Square
        public let piece: PieceKind
        public let promotion: ChessPromotion?
        public let result: Result
    }

    public struct Selection: Sendable {
        public let difficulty: TrainingDifficulty
        public let theme: TrainingTheme?

        public init(difficulty: TrainingDifficulty, theme: TrainingTheme?) {
            self.difficulty = difficulty
            self.theme = theme
        }
    }

    public enum Action: Sendable {
        case started
        case move(Move)
        case hint(number: Int)
        case reveal(number: Int)
        case history(PuzzleSession.HistoryStep)
        case selection(Selection)
        case paused
        case resumed
        case exited
        case solved(TrainingOutcome)
        case skipped
    }

    public let sessionID: TrainingSession.ID
    public let run: Run
    public let action: Action
    public let date: Date
    public let activeSeconds: Double
    public let sessionSeconds: Double
    public let thinkingSeconds: Double?
    public let mistakes: Int
}
