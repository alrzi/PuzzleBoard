// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension PuzzlePosition {
    /// Applies a single UCI ply to the current position, including its special-move rights.
    public mutating func applyChessMove(_ move: PuzzleMove, byWhite: Bool) -> Bool {
        guard let path = move.routes.first, path.count == 2, pieces[path[0]]?.isWhite == byWhite else {
            return false
        }
        return advanceChess(from: path[0], to: path[1], promotion: move.promotion)
    }

    mutating func advanceChess(from: Square, to: Square, promotion: ChessPromotion?) -> Bool {
        let bounds = 0..<8
        guard bounds.contains(from.row), bounds.contains(from.column), bounds.contains(to.row),
              bounds.contains(to.column),
              from != to,
              let piece = pieces[from], pieces[to]?.isWhite != piece.isWhite, pieces[to]?.kind != .king
        else {
            return false
        }
        let promotes = piece.kind == .pawn && to.row == (piece.isWhite ? 0 : 7)
        guard promotes == (promotion != nil) else {
            return false
        }

        var next = self
        guard next.prepareChessMove(from: from, to: to, piece: piece) else {
            return false
        }
        next.pieces[from] = nil
        next.pieces[to] = Piece(kind: promotion?.kind ?? piece.kind, isWhite: piece.isWhite)
        guard !next.inCheck(white: piece.isWhite) else {
            return false
        }
        next.updateRights(from: from, to: to, piece: piece)
        self = next
        return true
    }

    func isMate(againstWhite white: Bool) -> Bool {
        guard let king = pieces.first(where: { $0.value == Piece(kind: .king, isWhite: white) })?.key else {
            return false
        }
        let checker = pieces.first { square, piece in
            piece.isWhite != white && attacks(king, from: square, with: piece)
        }
        guard let checker else {
            return false
        }
        if canEscape(from: king, targets: king.adjacentChessSquares, pawn: false) {
            return false
        }

        // A non-king reply must capture the checker or block its ray. En passant can capture off-target.
        var targets = [checker.key]
        if checker.value.kind != .knight {
            let rowStep = (king.row - checker.key.row).signum()
            let columnStep = (king.column - checker.key.column).signum()
            let distance = max(abs(king.row - checker.key.row), abs(king.column - checker.key.column))
            for step in 1..<distance {
                targets.append(Square(
                    row: checker.key.row + rowStep * step,
                    column: checker.key.column + columnStep * step,
                ))
            }
        }
        if let enPassant {
            targets.append(enPassant)
        }
        for (from, piece) in pieces where piece.isWhite == white && piece.kind != .king {
            if canEscape(from: from, targets: targets, pawn: piece.kind == .pawn) {
                return false
            }
        }
        return true
    }

    private func canEscape(from: Square, targets: [Square], pawn: Bool) -> Bool {
        for to in targets {
            // All promotion choices occupy the same square and expose the same lines to our king.
            let promotes = pawn && (to.row == 0 || to.row == 7)
            var reply = self
            if reply.advanceChess(from: from, to: to, promotion: promotes ? .queen : nil) {
                return true
            }
        }
        return false
    }

    private mutating func prepareChessMove(from: Square, to: Square, piece: Piece) -> Bool {
        if piece.kind == .pawn {
            return preparePawnMove(from: from, to: to, piece: piece)
        }
        if piece.kind == .king, abs(to.column - from.column) == 2 {
            return prepareCastling(from: from, to: to, white: piece.isWhite)
        }
        return attacks(to, from: from, with: piece)
    }

    private mutating func preparePawnMove(from: Square, to: Square, piece: Piece) -> Bool {
        let step = piece.isWhite ? -1 : 1
        let rows = to.row - from.row
        if from.column == to.column {
            guard pieces[to] == nil else {
                return false
            }
            let startRow = piece.isWhite ? 6 : 1
            let between = from.with(row: from.row + step)
            return rows == step || (from.row == startRow && rows == 2 * step && pieces[between] == nil)
        }
        guard rows == step, abs(to.column - from.column) == 1 else {
            return false
        }
        if pieces[to] != nil {
            return true
        }
        let victim = Square(row: from.row, column: to.column)
        guard to == enPassant, pieces[victim] == Piece(kind: .pawn, isWhite: !piece.isWhite) else {
            return false
        }
        pieces[victim] = nil
        return true
    }

    private mutating func prepareCastling(from: Square, to: Square, white: Bool) -> Bool {
        let row = white ? 7 : 0
        let rook = Square(row: row, column: to.column == 6 ? 7 : 0)
        let transit = Square(row: row, column: to.column == 6 ? 5 : 3)
        guard from == Square(row: row, column: 4), to.row == row, to.column == 6 || to.column == 2,
              castlingRooks.contains(rook), pieces[rook] == Piece(kind: .rook, isWhite: white),
              clearRay(from: from, rows: 0, columns: rook.column - from.column),
              !isAttacked(from, byWhite: !white), !isAttacked(transit, byWhite: !white)
        else {
            return false
        }
        pieces[transit] = pieces.removeValue(forKey: rook)
        return true
    }

    private mutating func updateRights(from: Square, to: Square, piece: Piece) {
        if piece.kind == .king {
            let row = piece.isWhite ? 7 : 0
            castlingRooks.remove(Square(row: row, column: 0))
            castlingRooks.remove(Square(row: row, column: 7))
        }
        castlingRooks.remove(from)
        castlingRooks.remove(to)
        if piece.kind == .pawn, abs(to.row - from.row) == 2 {
            enPassant = from.with(row: (from.row + to.row) / 2)
        }
        else {
            enPassant = nil
        }
    }

    private func inCheck(white: Bool) -> Bool {
        guard let king = pieces.first(where: { $0.value == Piece(kind: .king, isWhite: white) }) else {
            return false
        }
        return isAttacked(king.key, byWhite: !white)
    }

    func isAttacked(_ square: Square, byWhite white: Bool) -> Bool {
        pieces.contains { from, piece in
            piece.isWhite == white && attacks(square, from: from, with: piece)
        }
    }
}
