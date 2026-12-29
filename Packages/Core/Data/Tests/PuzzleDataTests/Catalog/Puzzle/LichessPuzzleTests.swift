// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
@testable import PuzzleData
import Testing

@Suite("Playing Lichess chess puzzles")
struct LichessPuzzleTests {
    @Test
    func `the published example starts after the black setup move and ends in the recorded mate`() throws {
        // Given
        let record = ChessPuzzleRecord(
            id: "00sHx",
            rating: 1760,
            fen: "q3k1nr/1pp1nQpp/3p4/1P2p3/4P3/B1PP1b2/B5PP/5K2 b k - 0 17",
            moves: "e8d7 a2e6 d7d8 f7f8",
            themes: "mate mateIn2 middlegame short",
        )

        // When
        let puzzle = try record.puzzle()
        var session = PuzzleSession(puzzle: puzzle)

        // Then
        #expect(puzzle.id == "00sHx")
        #expect(puzzle.difficulty == 1760)
        #expect(puzzle.whiteToMove)
        #expect(puzzle.objective == .checkmate(moves: 2))
        #expect(session.pieces[cell("e8")] == nil)
        #expect(session.pieces[cell("d7")] == Piece(kind: .king, isWhite: false))

        // When
        try play(&session, "a2", "e6")
        try play(&session, "f7", "f8")

        // Then
        #expect(session.isComplete)
        guard case let .checkmate(mate) = session.completion?.reason else {
            Issue.record("Expected the source mate")
            return
        }
        #expect(mate.king == cell("d8"))
    }

    @Test(arguments: [
        ("mateIn1 equality", PuzzleObjective.checkmate(moves: 1)),
        ("equality crushing advantage", .equality),
        ("crushing advantage", .winning),
        ("advantage", .advantage),
        ("short endgame", .completeLine),
    ])
    func `source themes select the puzzle objective`(themes: String, expected: PuzzleObjective) throws {
        // Given
        let record = ChessPuzzleRecord(
            id: "mate",
            rating: 900,
            fen: "6k1/5ppp/2p5/8/8/8/1R6/R5K1 b - - 0 1",
            moves: "c6c5 a1a8",
            themes: themes,
        )

        // When
        let puzzle = try record.puzzle()

        // Then
        #expect(puzzle.objective == expected)
    }

    @Test
    func `both castling moves relocate the rook on setup and on the black player's turn`() throws {
        // Given
        let puzzle = try entry("r3k2r/8/8/8/8/8/8/R3K2R w KQkq - 0 1", "e1c1 e8g8")
        var session = PuzzleSession(puzzle: puzzle)

        // When
        try play(&session, "e8", "g8")

        // Then
        #expect(!puzzle.whiteToMove)
        #expect(session.pieces[cell("c1")] == Piece(kind: .king, isWhite: true))
        #expect(session.pieces[cell("d1")] == Piece(kind: .rook, isWhite: true))
        #expect(session.pieces[cell("f8")] == Piece(kind: .rook, isWhite: false))
        #expect(session.pieces[cell("g8")] == Piece(kind: .king, isWhite: false))
        #expect(session.pieces[cell("a1")] == nil)
        #expect(session.pieces[cell("h8")] == nil)
    }

    @Test
    func `an automatic castling reply also moves the rook`() throws {
        // Given
        let puzzle = try entry("r3k2r/8/8/8/8/8/8/RN2K2R w KQkq - 0 1", "b1a3 a8a7 e1c1 a7a6")
        var session = PuzzleSession(puzzle: puzzle)

        // When
        try play(&session, "a8", "a7")

        // Then
        #expect(session.pieces[cell("d1")] == Piece(kind: .rook, isWhite: true))
        #expect(session.pieces[cell("c1")] == Piece(kind: .king, isWhite: true))
        #expect(session.pieces[cell("a1")] == nil)
        #expect(session.expectedPath == [cell("a7"), cell("a6")])
    }

    @Test
    func `en passant is honored from the FEN target and from a double pawn push`() throws {
        // Given
        let setupCapture = try entry("7k/8/8/3pP3/8/8/8/K7 w - d6 0 1", "e5d6 h8g7")
        let playerCapture = try entry("7k/3p4/8/4P3/8/8/8/K7 b - - 0 1", "d7d5 e5d6")
        let replyCapture = try entry("7k/3p4/8/4P3/8/8/8/K7 w - - 0 1", "a1b1 d7d5 e5d6 h8g7")

        // When
        let afterSetup = PuzzleSession(puzzle: setupCapture)
        var afterPlayer = PuzzleSession(puzzle: playerCapture)
        var afterReply = PuzzleSession(puzzle: replyCapture)
        try play(&afterPlayer, "e5", "d6")
        try play(&afterReply, "d7", "d5")

        // Then
        for position in [afterSetup, afterPlayer, afterReply] {
            #expect(position.pieces[cell("d6")] == Piece(kind: .pawn, isWhite: true))
            #expect(position.pieces[cell("d5")] == nil)
            #expect(position.pieces[cell("e5")] == nil)
        }
    }

    @Test
    func `a player must select the actual promotion and can retry without moving the pawn`() throws {
        // Given
        let puzzle = try entry("7k/P7/8/8/8/8/1p6/7K w - - 0 1", "a7a8n b2b1r")
        var session = PuzzleSession(puzzle: puzzle)
        let initial = session.pieces
        let origin = cell("b2")
        let destination = cell("b1")

        // When
        session.tap(origin)
        let omitted = session.tap(destination)
        let wrong = session.tap(destination, promotion: .queen)

        // Then
        #expect(initial[cell("a8")] == Piece(kind: .knight, isWhite: true))
        #expect(session.needsPromotion(to: destination))
        #expect(!omitted)
        #expect(!wrong)
        #expect(session.pieces == initial)
        #expect(session.selected == origin)

        // When
        let accepted = session.tap(destination, promotion: .rook)

        // Then
        #expect(accepted)
        #expect(session.pieces[destination] == Piece(kind: .rook, isWhite: false))
        #expect(session.completion?.reason == .advantage)
    }

    @Test
    func `the automatic reply preserves its underpromotion`() throws {
        // Given
        let puzzle = try entry("7k/P7/8/8/8/8/1p6/7K b - - 0 1", "h8g7 h1g2 b2b1b a7a8q")
        var session = PuzzleSession(puzzle: puzzle)

        // When
        try play(&session, "h1", "g2")

        // Then
        #expect(session.pieces[cell("b1")] == Piece(kind: .bishop, isWhite: false))
        #expect(session.expectedPromotion == .queen)
        #expect(session.remainingPlayerMoves == 1)
    }

    @Test
    func `another legal checkmate wins and an ordinary alternative does not`() throws {
        // Given
        let puzzle = try ChessPuzzleRecord(
            id: "mate",
            rating: 900,
            fen: "6k1/5ppp/2p5/8/8/8/1R6/R5K1 b - - 0 1",
            moves: "c6c5 a1a8",
            themes: "mate mateIn1",
        ).puzzle()
        var session = PuzzleSession(puzzle: puzzle)
        let before = session.pieces

        // When
        session.tap(cell("b2"))
        let nonMate = session.tap(cell("b7"))

        // Then
        #expect(!nonMate)
        #expect(session.pieces == before)

        // When
        let mate = session.tap(cell("b8"))

        // Then
        #expect(mate)
        #expect(session.completion?.end == cell("b8"))
        #expect(session.isComplete)
    }

    @Test(arguments: [
        ("7k/8/8/3pP3/8/8/8/K7 w - - 0 1", "e5d6 h8g7"),
        ("r3k2r/8/8/8/8/8/8/R3K2R w - - 0 1", "e1c1 e8g8"),
        ("5rk1/8/8/8/8/8/8/4K2R w K - 0 1", "e1g1 g8g7"),
        ("7k/P7/8/8/8/8/1p6/7K w - - 0 1", "a7a8x b2b1r"),
    ])
    func `illegal or malformed source moves are rejected`(fen: String, moves: String) {
        // Given
        let record = ChessPuzzleRecord(id: "bad", rating: 1, fen: fen, moves: moves, themes: "")

        // When
        let puzzle = try? record.puzzle()

        // Then
        #expect(puzzle == nil)
    }

    private func entry(_ fen: String, _ moves: String) throws -> Puzzle {
        try ChessPuzzleRecord(id: "entry", rating: 1400, fen: fen, moves: moves, themes: "advantage")
            .puzzle()
    }

    private func play(_ session: inout PuzzleSession, _ from: String, _ to: String) throws {
        let originAccepted = session.tap(cell(from))
        let landingAccepted = session.tap(cell(to))
        try #require(originAccepted && landingAccepted)
    }

    private func cell(_ name: String) -> Square {
        let file = name.utf8.first ?? 97
        let rank = name.utf8.last ?? 49
        return Square(row: Int(56 - rank), column: Int(file - 97))
    }
}
