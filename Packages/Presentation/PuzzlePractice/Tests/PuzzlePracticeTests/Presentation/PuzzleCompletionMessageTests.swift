// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzlePractice
import Testing

@Suite("Explaining the final position")
struct PuzzleCompletionMessageTests {
    @Test(arguments: [
        (
            PracticePuzzles.queenMate,
            ["Белый ферзь с b4 даёт шах королю на a4", "белый король с c4"],
            ["white queen on b4 checks the king on a4", "white king on c4"],
        ),
        (
            PracticePuzzles.discoveredMate,
            ["После хода с g7 на f6", "белая ладья с g1 даёт шах королю на g8"],
            ["After the move from g7 to f6", "white rook on g1 checks the king on g8"],
        ),
        (
            PracticePuzzles.midJumpPromotion,
            ["с c5 через a3 и c1 на h6", "На c1 шашка дошла до последнего ряда и стала дамкой"],
            ["from c5 via a3 and c1 to h6", "back rank on c1 and became a king"],
        ),
        (
            PracticePuzzles.kingCapture,
            ["с 16 через 32 и 19 на 5", "взяли 3 шашки без потерь"],
            ["from 16 via 32 and 19 to 5", "captured 3 checkers without losing any pieces"],
        ),
        (
            PracticePuzzles.exchange,
            ["с 11 через 22 и 31 на 42", "взяли 3 шашки и отдали 1, выиграв 2 шашки"],
            ["from 11 via 22 and 31 to 42", "took 3 checkers and lost 1, for a net gain of 2 checkers"],
        ),
        (
            PracticePuzzles.safeMove,
            ["После хода с 21 на 26", "не может взять ни одну вашу шашку в ответ"],
            ["After the move from 21 to 26", "cannot capture any of your pieces"],
        ),
    ])
    func `the recap describes the played route and the reason it worked`(
        puzzle: Puzzle,
        russian: [String],
        english: [String],
    ) async throws {
        // Given
        let expected = PracticeTestLanguage.isRussian ? russian : english
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let model = try await loadPractice(puzzle: puzzle, progress: progress)

        // When
        for (index, turn) in puzzle.solution.enumerated() where index.isMultiple(of: 2) {
            let route = try #require(turn.routes.last)
            for square in route {
                model.send(.squareTapped(square))
            }
            for _ in model.board.session.replySteps {
                model.send(.replyLanded)
            }
        }

        // Then
        #expect(model.board.session.isComplete)
        for phrase in expected {
            #expect(model.board.feedbackMessage.localizedCaseInsensitiveContains(phrase))
        }
        #expect(model.screen.hintDescription == nil)
    }
}
