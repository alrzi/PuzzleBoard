// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

struct DraughtsPuzzlePayload: Decodable {
    private static let pieceKinds: [Character: PieceKind] = [
        "M": .man, "m": .man, "C": .crowned, "c": .crowned,
    ]

    let id: Puzzle.ID
    let difficulty: Int
    let goal: String
    let whiteToMove: Bool
    let position: String
    let moves: [[[Int]]]

    func puzzle(for discipline: Discipline, theme: TrainingTheme) throws -> Puzzle {
        let size = discipline.size
        guard discipline != .chess, !id.isEmpty, position.count == size * size, !moves.count.isMultiple(of: 2) else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        let objective = try puzzleObjective()
        let pieces = try initialPieces(for: discipline)
        let solution = try moves.enumerated().map { ply, alternatives in
            try move(alternatives, size: size, isFinal: ply == moves.count - 1)
        }
        return Puzzle(
            id: id,
            discipline: discipline,
            difficulty: difficulty,
            whiteToMove: whiteToMove,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: solution,
            objective: objective,
            theme: theme,
        )
    }

    private func move(_ alternatives: [[Int]], size: Int, isFinal: Bool) throws -> PuzzleMove {
        guard let first = alternatives.first else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        let routes = try alternatives.map { cells in
            guard cells.count >= 2, cells.first == first.first, isFinal || cells.last == first.last else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            return try route(cells, size: size)
        }
        return PuzzleMove(routes: routes, promotion: nil)
    }

    private func route(_ cells: [Int], size: Int) throws -> [Square] {
        let bounds = 0..<(size * size)
        return try cells.map { cell in
            guard bounds.contains(cell) else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            return Square(row: cell / size, column: cell % size)
        }
    }

    private func puzzleObjective() throws(PuzzleArchiveError) -> PuzzleObjective {
        switch goal {
        case "crown":
            return .promotion

        case "safe":
            return .safeMove

        case "gain":
            return .captures(count: nil)

        default:
            let prefix = "take "
            guard goal.hasPrefix(prefix), let count = Int(goal.dropFirst(prefix.count)), count > 0 else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            return .captures(count: count)
        }
    }

    private func initialPieces(for discipline: Discipline) throws(PuzzleArchiveError) -> [Square: Piece] {
        let size = discipline.size
        var pieces: [Square: Piece] = [:]
        for (cell, symbol) in position.enumerated() where symbol != "." {
            guard let kind = Self.pieceKinds[symbol] else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            let square = Square(row: cell / size, column: cell % size)
            pieces[square] = Piece(kind: kind, isWhite: symbol.isUppercase)
        }
        return pieces
    }
}
