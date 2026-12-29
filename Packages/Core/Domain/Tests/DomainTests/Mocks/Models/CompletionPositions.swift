// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

enum CompletionPositions {
    static let queenMate = position(
        .chess,
        .checkmate(moves: 1),
        theme: .mate,
        whiteToMove: true,
        white: [.king: [34], .queen: [26]],
        black: [.king: [32], .queen: [63], .pawn: [16]],
        moves: [[[26, 33]]],
    )
    static let discoveredMate = position(
        .chess,
        .checkmate(moves: 1),
        theme: .mate,
        whiteToMove: true,
        white: [.king: [58], .rook: [62], .bishop: [14]],
        black: [.king: [6], .pawn: [13, 15], .knight: [21]],
        moves: [[[14, 21]]],
    )
    static let midJumpPromotion = position(
        .russian,
        .promotion,
        theme: .promotion,
        whiteToMove: false,
        white: [.man: [30, 33, 49, 56]],
        black: [.man: [8, 19, 24, 26]],
        moves: [[[26, 40, 58, 23]]],
    )
    static let materialExchange = position(
        .russian,
        .captures(count: 3),
        theme: .capture,
        whiteToMove: false,
        white: [.man: [24, 33, 37, 42, 44, 49, 56]],
        black: [.man: [5, 12, 14, 21, 23, 30, 39]],
        moves: [[[21, 28]], [[37, 19]], [[12, 26, 40, 58, 37]]],
    )
    static let safeMove = position(
        .international,
        .safeMove,
        theme: .safety,
        whiteToMove: false,
        white: [.man: [74]],
        black: [.man: [41]],
        moves: [[[41, 50]]],
    )
    static let alternateLandings = position(
        .international,
        .captures(count: 3),
        theme: .capture,
        whiteToMove: true,
        white: [.crowned: [30]],
        black: [.man: [52, 54, 27]],
        moves: [[[30, 63, 45, 9], [30, 63, 36, 9]]],
    )

    /// Square offsets run left to right from the top rank on each board.
    private static func position(
        _ discipline: Discipline,
        _ objective: PuzzleObjective,
        theme: TrainingTheme,
        whiteToMove: Bool,
        white: [PieceKind: [Int]],
        black: [PieceKind: [Int]],
        moves: [[[Int]]],
    ) -> Puzzle {
        func square(_ offset: Int) -> Square {
            Square(row: offset / discipline.size, column: offset % discipline.size)
        }
        var pieces: [Square: Piece] = [:]
        for (isWhite, groups) in [(true, white), (false, black)] {
            for (kind, offsets) in groups {
                for offset in offsets {
                    pieces[square(offset)] = Piece(kind: kind, isWhite: isWhite)
                }
            }
        }
        return Puzzle(
            id: "completion",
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
