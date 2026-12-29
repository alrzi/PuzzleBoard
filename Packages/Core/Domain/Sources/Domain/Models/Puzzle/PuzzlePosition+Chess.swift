// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

extension PuzzlePosition {
    /// The solution certifies mate. Locate the pieces delivering check in the played position.
    func checkmate(byWhite: Bool) -> PuzzleCompletion.Checkmate? {
        guard let king = pieces.first(where: { $0.value.kind == .king && $0.value.isWhite != byWhite })?.key else {
            return nil
        }
        let checkers = pieces
            .compactMap { square, piece -> Square? in
                guard piece.isWhite == byWhite, attacks(king, from: square, with: piece) else {
                    return nil
                }
                return square
            }
            .sorted { ($0.row, $0.column) < ($1.row, $1.column) }
        guard !checkers.isEmpty else {
            return nil
        }
        return PuzzleCompletion.Checkmate(
            checkers: checkers,
            king: king,
            escape: coveredEscape(near: king, byWhite: byWhite, excluding: Set(checkers)),
        )
    }

    private func coveredEscape(
        near king: Square,
        byWhite: Bool,
        excluding checkers: Set<Square>,
    ) -> PuzzleCompletion.CoveredEscape? {
        let guards = pieces.lazy.filter { $0.value.isWhite == byWhite && !checkers.contains($0.key) }
            .sorted { ($0.key.row, $0.key.column) < ($1.key.row, $1.key.column) }
        for flight in king.adjacentChessSquares where pieces[flight] == nil {
            if let guardPiece = guards.first(where: { attacks(flight, from: $0.key, with: $0.value) }) {
                return PuzzleCompletion.CoveredEscape(square: flight, guardSquare: guardPiece.key)
            }
        }
        return nil
    }

    func attacks(_ target: Square, from: Square, with piece: Piece) -> Bool {
        guard from != target else {
            return false
        }
        let rows = target.row - from.row
        let columns = target.column - from.column
        let diagonal = abs(rows) == abs(columns)
        let straight = rows == 0 || columns == 0
        switch piece.kind {
        case .pawn: return rows == (piece.isWhite ? -1 : 1) && abs(columns) == 1
        case .knight: return abs(rows) * abs(columns) == 2
        case .king: return max(abs(rows), abs(columns)) == 1
        case .bishop: return diagonal && clearRay(from: from, rows: rows, columns: columns)
        case .rook: return straight && clearRay(from: from, rows: rows, columns: columns)
        case .queen: return (straight || diagonal) && clearRay(from: from, rows: rows, columns: columns)
        case .man, .crowned: return false
        }
    }

    func clearRay(from: Square, rows: Int, columns: Int) -> Bool {
        let distance = max(abs(rows), abs(columns))
        return (1..<distance).allSatisfy { step in
            let square = Square(row: from.row + rows.signum() * step, column: from.column + columns.signum() * step)
            return pieces[square] == nil
        }
    }
}
