// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Choosing a promotion piece")
struct PuzzlePromotionTests {
    @Test
    func `dismissing or choosing the wrong piece preserves the pawn for another try`() async throws {
        // Given
        let expectedResult = PracticeTestLanguage.isRussian ? "преимущество" : "advantage"
        let origin = Square(row: 6, column: 1)
        let destination = Square(row: 7, column: 1)
        let pieces = [
            Square(row: 0, column: 0): Piece(kind: .knight, isWhite: true),
            Square(row: 7, column: 7): Piece(kind: .king, isWhite: true),
            Square(row: 0, column: 7): Piece(kind: .king, isWhite: false),
            origin: Piece(kind: .pawn, isWhite: false),
        ]
        let puzzle = Puzzle(
            id: "underpromotion",
            discipline: .chess,
            difficulty: 1400,
            whiteToMove: false,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: [PuzzleMove(routes: [[origin, destination]], promotion: .rook)],
            objective: .advantage,
            theme: .promotion,
        )
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let model = try await loadPractice(puzzle: puzzle, progress: progress)

        // When
        model.send(.squareTapped(origin))
        model.send(.squareTapped(destination))

        // Then
        #expect(model.board.promotionDestination == destination)
        #expect(!model.board.session.isComplete)

        // When
        model.send(.promotionDismissed)
        model.send(.squareTapped(destination))
        model.send(.promotionSelected(.queen, at: destination))

        // Then
        #expect(model.board.promotionDestination == nil)
        #expect(model.board.session.selected == origin)
        #expect(model.board.session.pieces[origin]?.kind == .pawn)
        #expect(model.progress.today == 0)

        // When
        model.send(.squareTapped(destination))
        model.send(.promotionSelected(.rook, at: destination))
        #expect(await model.screen.preparePuzzleAction(.next))

        // Then
        #expect(model.board.session.isComplete)
        #expect(model.board.session.pieces[destination]?.kind == .rook)
        #expect(model.progress.today == 1)
        #expect(model.board.feedbackMessage.contains(expectedResult))
    }
}
