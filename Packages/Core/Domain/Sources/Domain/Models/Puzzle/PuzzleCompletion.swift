// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct PuzzleCompletion: Equatable, Sendable {
    public struct Checkmate: Equatable, Sendable {
        public let checkers: [Square]
        public let king: Square
        public let escape: CoveredEscape?
    }

    public struct CoveredEscape: Equatable, Sendable {
        public let square: Square
        public let guardSquare: Square
    }

    public struct Captures: Equatable, Sendable {
        public let taken: Int
        public let lost: Int
    }

    public enum Reason: Equatable, Sendable {
        case checkmate(Checkmate)
        case promotion(Square)
        case captures(Captures)
        case safeMove
        case equality
        case advantage
        case winning
        case lineCompleted
    }

    public let start: Square
    public let end: Square
    public let path: [Square]
    public let reason: Reason

    init?(puzzle: Puzzle, position: PuzzlePosition, path: [Square]) {
        guard let origin = path.first, let destination = path.last else {
            return nil
        }
        start = origin
        end = destination
        self.path = path
        switch puzzle.objective {
        case .checkmate:
            reason = position.checkmate(byWhite: puzzle.whiteToMove).map(Reason.checkmate) ?? .lineCompleted

        case .promotion:
            reason = position.promotion.map(Reason.promotion) ?? .lineCompleted

        case .captures:
            let ownBefore = puzzle.pieces.values.count { $0.isWhite == puzzle.whiteToMove }
            let ownAfter = position.pieces.values.count { $0.isWhite == puzzle.whiteToMove }
            let lost = ownBefore - ownAfter
            let taken = puzzle.pieces.count - position.pieces.count - lost
            reason = .captures(Captures(taken: taken, lost: lost))

        case .safeMove:
            reason = .safeMove

        case .equality:
            reason = .equality

        case .advantage:
            reason = .advantage

        case .winning:
            reason = .winning

        case .completeLine:
            reason = .lineCompleted
        }
    }
}
