// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

@Suite("Legal replies to check")
struct ChessEscapeTests {
    @Test
    func `mate agrees with exhaustive replies for sliding and knight checks`() {
        // Given
        let king = Square(row: 0, column: 0)
        let rook = Square(row: 0, column: 7)
        let knight = Square(row: 1, column: 2)
        let defender = Square(row: 3, column: 2)
        let base = [
            king: Piece(kind: .king, isWhite: false),
            Square(row: 2, column: 0): Piece(kind: .king, isWhite: true),
        ]
        let checks = [
            [rook: Piece(kind: .rook, isWhite: true)],
            [knight: Piece(kind: .knight, isWhite: true)],
            [rook: Piece(kind: .rook, isWhite: true), knight: Piece(kind: .knight, isWhite: true)],
        ]
        for check in checks {
            var pieces = base.merging(check) { _, piece in piece }
            for kind: PieceKind? in [nil, .rook, .knight, .bishop, .queen, .pawn] {
                pieces[defender] = kind.map { Piece(kind: $0, isWhite: false) }
                let position = PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil)

                // When
                let mate = position.isMate(againstWhite: false)

                // Then
                #expect(mate == !hasBlackReply(position))
            }
        }
    }

    @Test
    func `en passant is the only escape from a pawn check`() {
        // Given
        let king = Square(row: 4, column: 4)
        var pieces = Dictionary(uniqueKeysWithValues: king.adjacentChessSquares.map { square in
            (square, Piece(kind: .pawn, isWhite: true))
        })
        pieces[king] = Piece(kind: .king, isWhite: true)
        pieces[Square(row: 3, column: 3)] = Piece(kind: .pawn, isWhite: false)
        pieces[Square(row: 2, column: 2)] = Piece(kind: .king, isWhite: false)
        var position = PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: Square(row: 2, column: 3))

        // When
        let canEscape = !position.isMate(againstWhite: true)
        position.enPassant = nil

        // Then
        #expect(canEscape)
        #expect(position.isMate(againstWhite: true))
    }

    private func hasBlackReply(_ position: PuzzlePosition) -> Bool {
        for (from, piece) in position.pieces where !piece.isWhite {
            for index in 0..<64 {
                let target = Square(row: index / 8, column: index % 8)
                var trial = position
                let promotion: ChessPromotion? = piece.kind == .pawn && target.row == 7 ? .queen : nil
                if trial.advanceChess(from: from, to: target, promotion: promotion) {
                    return true
                }
            }
        }
        return false
    }
}
