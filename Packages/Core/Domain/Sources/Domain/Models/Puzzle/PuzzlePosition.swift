// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// Victims remain blockers until the end of a draughts capture sequence.
public struct PuzzlePosition: Sendable {
    private var captured: Set<Square> = []
    private(set) var promotion: Square?
    var castlingRooks: Set<Square>
    var enPassant: Square?
    var pieces: [Square: Piece]

    public init(pieces: [Square: Piece], castlingRooks: Set<Square>, enPassant: Square?) {
        self.pieces = pieces
        self.castlingRooks = castlingRooks
        self.enPassant = enPassant
    }

    mutating func advance(
        from: Square,
        to: Square,
        in discipline: Discipline,
        ending: Bool,
        promotingTo promotionPiece: ChessPromotion?,
    ) -> Bool {
        if discipline == .chess {
            return advanceChess(from: from, to: to, promotion: promotionPiece)
        }
        let bounds = 0..<discipline.size
        guard bounds.contains(from.row), bounds.contains(from.column), bounds.contains(to.row),
              bounds.contains(to.column),
              let piece = pieces[from], from != to
        else {
            return false
        }
        let startsMove = captured.isEmpty
        guard pieces[to] == nil, traceDiagonal(from: from, to: to, piece: piece) else {
            return false
        }
        if startsMove {
            promotion = nil
        }
        pieces[from] = nil
        let farRow = piece.isWhite ? 0 : discipline.size - 1
        if piece.kind == .man, to.row == farRow, discipline == .russian || ending {
            pieces[to] = Piece(kind: .crowned, isWhite: piece.isWhite)
            promotion = to
        }
        else {
            pieces[to] = piece
        }
        if ending {
            for square in captured {
                pieces[square] = nil
            }
            captured.removeAll(keepingCapacity: true)
        }
        return true
    }

    private mutating func traceDiagonal(from: Square, to: Square, piece: Piece) -> Bool {
        let rows = to.row - from.row
        let columns = to.column - from.column
        guard abs(rows) == abs(columns), rows != 0 else {
            return false
        }
        var victim: Square?
        for distance in 1..<abs(rows) {
            let square = Square(
                row: from.row + rows.signum() * distance,
                column: from.column + columns.signum() * distance,
            )
            guard let blocker = pieces[square] else {
                continue
            }
            guard blocker.isWhite != piece.isWhite, !captured.contains(square), victim == nil else {
                return false
            }
            victim = square
        }
        if let victim {
            captured.insert(victim)
        }
        return true
    }
}
