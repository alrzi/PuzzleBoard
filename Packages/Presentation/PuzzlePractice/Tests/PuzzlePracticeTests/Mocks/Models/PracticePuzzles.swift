// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

nonisolated enum PracticePuzzles {
    static let queenMate = position(
        "queen-mate",
        .chess,
        .checkmate(moves: 1),
        .mate,
        whiteToMove: true,
        white: [34: .king, 26: .queen],
        black: [32: .king, 63: .queen, 16: .pawn],
        moves: [[[26, 33]]],
    )
    static let discoveredMate = position(
        "discovered-mate",
        .chess,
        .checkmate(moves: 1),
        .mate,
        whiteToMove: true,
        white: [58: .king, 62: .rook, 14: .bishop],
        black: [6: .king, 13: .pawn, 15: .pawn, 21: .knight],
        moves: [[[14, 21]]],
    )
    static let mutualAttack = position(
        "mutual-attack",
        .chess,
        .advantage,
        .endgame,
        whiteToMove: true,
        white: [60: .king, 56: .rook, 52: .pawn],
        black: [4: .king, 8: .rook, 37: .knight],
        moves: [[[56, 8]]],
    )
    static let rookCapture = position(
        "rook-capture",
        .chess,
        .advantage,
        .endgame,
        whiteToMove: true,
        white: [60: .king, 56: .rook],
        black: [4: .king, 9: .pawn],
        moves: [[[56, 8]], [[4, 3]], [[8, 9]]],
    )
    static let multiCapture = position(
        "multi-capture",
        .russian,
        .promotion,
        .promotion,
        whiteToMove: false,
        white: [28: .man, 30: .man, 35: .man, 39: .man, 46: .man],
        black: [3: .man, 8: .man, 10: .man, 23: .man, 24: .man],
        moves: [[[23, 37, 55]], [[28, 19]], [[10, 28, 42]], [[39, 30]], [[55, 62]]],
    )
    static let midJumpPromotion = position(
        "mid-jump-promotion",
        .russian,
        .promotion,
        .promotion,
        whiteToMove: false,
        white: [30: .man, 33: .man, 49: .man, 56: .man],
        black: [8: .man, 19: .man, 24: .man, 26: .man],
        moves: [[[26, 40, 58, 23]]],
    )
    static let kingCapture = position(
        "king-capture",
        .international,
        .captures(count: 3),
        .kings,
        whiteToMove: true,
        white: [30: .crowned],
        black: [52: .man, 54: .man, 27: .man],
        moves: [[[30, 63, 45, 9], [30, 63, 36, 9]]],
    )
    static let exchange = position(
        "exchange",
        .international,
        .captures(count: 2),
        .combination,
        whiteToMove: false,
        white: [52: .man, 54: .man, 72: .man],
        black: [21: .man, 32: .man],
        moves: [[[32, 43]], [[54, 32]], [[21, 43, 61, 83]]],
    )
    static let safeMove = position(
        "safe-move",
        .international,
        .safeMove,
        .safety,
        whiteToMove: false,
        white: [74: .man],
        black: [41: .man],
        moves: [[[41, 50]]],
    )

    /// Squares are numbered from zero, left to right starting on the top row.
    private static func position(
        _ id: Puzzle.ID,
        _ discipline: Discipline,
        _ objective: PuzzleObjective,
        _ theme: TrainingTheme,
        whiteToMove: Bool,
        white: [Int: PieceKind],
        black: [Int: PieceKind],
        moves: [[[Int]]],
    ) -> Puzzle {
        func square(_ offset: Int) -> Square {
            Square(row: offset / discipline.size, column: offset % discipline.size)
        }
        var pieces: [Square: Piece] = [:]
        for (isWhite, side) in [(true, white), (false, black)] {
            for (offset, kind) in side {
                pieces[square(offset)] = Piece(kind: kind, isWhite: isWhite)
            }
        }
        return Puzzle(
            id: id,
            discipline: discipline,
            difficulty: 1,
            whiteToMove: whiteToMove,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: moves.map { routes in PuzzleMove(routes: routes.map { $0.map(square) }, promotion: nil) },
            objective: objective,
            theme: theme,
        )
    }
}
