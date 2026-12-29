// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// A single landing of the opponent's reply, with the position just before it.
public struct PuzzleReplyStep: Sendable {
    public struct Movement: Sendable {
        public let from: Square
        public let to: Square
    }

    public let pieces: [Square: Piece]
    public let move: Movement
    public let rook: Movement?

    init(pieces: [Square: Piece], from: Square, to: Square) {
        self.pieces = pieces
        move = Movement(from: from, to: to)
        if pieces[from]?.kind == .king, abs(from.column - to.column) == 2 {
            rook = Movement(
                from: from.with(column: to.column > from.column ? 7 : 0),
                to: from.with(column: (from.column + to.column) / 2),
            )
        }
        else {
            rook = nil
        }
    }
}
