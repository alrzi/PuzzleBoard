// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct ChessPuzzleRecord: FetchableRecord {
    private struct InitialPosition {
        let position: PuzzlePosition
        let whiteToMove: Bool
    }

    private static let kinds: [Character: PieceKind] = [
        "k": .king, "q": .queen, "r": .rook, "b": .bishop, "n": .knight, "p": .pawn,
    ]

    let id: Puzzle.ID
    let rating: Int
    let fen: String
    let moves: String
    let themes: String

    func puzzle() throws -> Puzzle {
        let initial = try initialPosition()
        let white = initial.whiteToMove
        let line = try moves.split(separator: " ").map(decodeMove)
        guard !id.isEmpty, line.count >= 2, line.count.isMultiple(of: 2), let setup = line.first else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        var start = initial.position
        guard start.applyChessMove(setup, byWhite: white) else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        let solution = Array(line.dropFirst())
        var replay = start
        for (index, move) in solution.enumerated() {
            guard replay.applyChessMove(move, byWhite: index.isMultiple(of: 2) ? !white : white) else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
        }
        return Puzzle(
            id: id,
            discipline: .chess,
            difficulty: rating,
            whiteToMove: !white,
            position: start,
            solution: solution,
            objective: objective(playerMoves: line.count / 2),
            theme: Self.theme(in: themes),
        )
    }

    private func initialPosition() throws -> InitialPosition {
        let fields = fen.split(separator: " ")
        guard fields.count == 6, fields[1] == "w" || fields[1] == "b" else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        let white = fields[1] == "w"
        let pieces = try board(fields[0])
        let rooks = try castlingRooks(fields[2])
        let target = fields[3] == "-" ? nil : try square(fields[3])
        if let target, target.row != (white ? 2 : 5) {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        return InitialPosition(
            position: PuzzlePosition(pieces: pieces, castlingRooks: rooks, enPassant: target),
            whiteToMove: white,
        )
    }

    private func board(_ placement: Substring) throws(PuzzleArchiveError) -> [Square: Piece] {
        var row = 0
        var column = 0
        var pieces: [Square: Piece] = [:]
        pieces.reserveCapacity(32)
        var whiteKings = 0
        var blackKings = 0
        for symbol in placement {
            if symbol == "/" {
                guard column == 8, row < 7 else {
                    throw PuzzleArchiveError.invalidPuzzle(id)
                }
                row += 1
                column = 0
            }
            else if let empty = symbol.wholeNumberValue, (1...8).contains(empty) {
                column += empty
            }
            else {
                guard column < 8, symbol.isASCII, let kind = Self.kinds[Character(symbol.lowercased())] else {
                    throw PuzzleArchiveError.invalidPuzzle(id)
                }
                let white = symbol.isUppercase
                if kind == .king {
                    whiteKings += white ? 1 : 0
                    blackKings += white ? 0 : 1
                }
                pieces[Square(row: row, column: column)] = Piece(kind: kind, isWhite: white)
                column += 1
            }
        }
        guard row == 7, column == 8, whiteKings == 1, blackKings == 1 else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        return pieces
    }

    private func castlingRooks(_ field: Substring) throws -> Set<Square> {
        if field == "-" {
            return []
        }
        return try Set(field.map { symbol in
            guard "KQkq".contains(symbol) else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            return Square(row: symbol.isUppercase ? 7 : 0, column: symbol.lowercased() == "k" ? 7 : 0)
        })
    }

    private func decodeMove(_ uci: Substring) throws -> PuzzleMove {
        let promotion: ChessPromotion?
        switch uci.count {
        case 4:
            promotion = nil

        case 5:
            guard let choice = ChessPromotion(rawValue: String(uci.suffix(1))) else {
                throw PuzzleArchiveError.invalidPuzzle(id)
            }
            promotion = choice

        default:
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        let from = try square(uci.prefix(2))
        let to = try square(uci.dropFirst(2).prefix(2))
        return PuzzleMove(routes: [[from, to]], promotion: promotion)
    }

    private func square(_ notation: Substring) throws(PuzzleArchiveError) -> Square {
        guard notation.utf8.count == 2, let file = notation.utf8.first, let rank = notation.utf8.last,
              (97...104).contains(file), (49...56).contains(rank)
        else {
            throw PuzzleArchiveError.invalidPuzzle(id)
        }
        return Square(row: Int(56 - rank), column: Int(file - 97))
    }

    private func objective(playerMoves: Int) -> PuzzleObjective {
        let tags = Set(themes.split(separator: " "))
        if tags.contains("mate") || tags.contains(where: { $0.hasPrefix("mateIn") }) {
            return .checkmate(moves: playerMoves)
        }
        if tags.contains("equality") {
            return .equality
        }
        if tags.contains("crushing") {
            return .winning
        }
        if tags.contains("advantage") {
            return .advantage
        }
        return .completeLine
    }

    static func theme(in themes: String) -> TrainingTheme {
        let tags = Set(themes.split(separator: " "))
        if tags.contains("fork") {
            return .fork
        }
        if !tags.isDisjoint(with: ["pin", "skewer"]) {
            return .pin
        }
        if !tags.isDisjoint(with: ["promotion", "underPromotion"]) {
            return .promotion
        }
        if tags.contains("mate") || tags.contains(where: { $0.hasPrefix("mateIn") }) {
            return .mate
        }
        if !tags.isDisjoint(with: ["defensiveMove"]) {
            return .defense
        }
        if !tags.isDisjoint(with: [
            "kingsideAttack",
            "queensideAttack",
            "attackingF2F7",
            "discoveredAttack",
            "doubleCheck",
            "xRayAttack",
        ]) {
            return .attack
        }
        if !tags.isDisjoint(with: ["sacrifice", "deflection", "attraction", "clearance", "interference"]) {
            return .combination
        }
        if tags.contains(where: { $0.lowercased().hasSuffix("endgame") }) {
            return .endgame
        }
        return .combination
    }
}

extension ChessPuzzleRecord {
    init(row: Row) throws {
        typealias Columns = PuzzleCatalogRecord.Columns
        let puzzleID = try row.decode(Puzzle.ID.self, forColumn: Columns.id)
        guard let position = try row.decode(String?.self, forColumn: Columns.fen),
              let solutionMoves = try row.decode(String?.self, forColumn: Columns.moves),
              let themeTags = try row.decode(String?.self, forColumn: Columns.themes)
        else {
            throw PuzzleArchiveError.invalidPuzzle(puzzleID)
        }
        try self.init(
            id: puzzleID,
            rating: row.decode(forColumn: Columns.rating),
            fen: position,
            moves: solutionMoves,
            themes: themeTags,
        )
    }
}
