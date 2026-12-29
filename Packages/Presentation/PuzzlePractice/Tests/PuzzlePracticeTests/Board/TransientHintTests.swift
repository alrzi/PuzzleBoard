// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzlePractice
import Testing

@Suite("Timed practice hints")
struct TransientHintTests {
    @Test
    func `an incorrect move shows its feedback until the next hint is requested`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.rookCapture)
        let path = model.board.session.expectedPath
        model.screen.coachTapped()
        model.send(.squareTapped(path[0]))
        let wrongDestination = try #require(model.board.session.pieces.first { square, piece in
            piece.isWhite != model.board.whiteToMove && square != path[1]
        }?.key)

        // When
        model.send(.squareTapped(wrongDestination))

        // Then
        #expect(model.screen.hintDescription == nil)
        #expect(model.board.feedbackMessage == String(localized: .feedbackIncorrect))
        let feedback = try #require(PracticeDetails.Message(
            feedback: model.board.feedback,
            message: model.board.feedbackMessage,
            hint: model.screen.hintDescription,
        ))
        #expect(!feedback.isHint)
        #expect(feedback.text == model.board.feedbackMessage)

        // When
        model.screen.coachTapped()

        // Then
        let hint = try #require(PracticeDetails.Message(
            feedback: model.board.feedback,
            message: model.board.feedbackMessage,
            hint: model.screen.hintDescription,
        ))
        #expect(hint.isHint)
        #expect(hint.text == model.screen.hintDescription)
    }

    @Test
    func `asking for a hint clears the selected piece and its feedback without moving it`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.rookCapture)
        let path = model.board.session.expectedPath
        let pieces = model.board.session.pieces
        let other = try #require(pieces.first { square, piece in
            square != path[0] && piece.isWhite == model.board.whiteToMove
        }?.key)
        model.send(.squareTapped(other))
        try #require(model.board.session.selected == other)

        // When
        model.screen.coachTapped()

        // Then
        #expect(model.board.session.selected == nil)
        #expect(model.board.feedback.isInitial)
        #expect(model.screen.boardHint == .origin(path[0]))
        #expect(model.board.session.pieces == pieces)
        #expect(!model.board.session.canStepBackward)

        // When
        model.send(.squareTapped(path[0]))
        model.screen.coachTapped()

        // Then
        #expect(model.board.session.selected == nil)
        #expect(model.screen.boardHint == .route(path))

        // When
        model.send(.squareTapped(path[0]))
        model.screen.coachTapped()

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(model.board.session.selected == path[0])
    }

    @Test
    func `promoting a hint to a route restarts the three seconds for its text and marking`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.rookCapture)
        let path = model.board.session.expectedPath
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(2))
        #expect(model.screen.boardHint == .origin(path[0]))
        #expect(model.screen.hintDescription != nil)

        // When
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(1.5))
        try await waitForPractice { model.clock.hasTimer(in: .seconds(1.5)) }

        // Then
        #expect(model.screen.boardHint == .route(path))
        #expect(model.screen.hintDescription != nil)

        // When
        model.clock.advance(by: .seconds(1.5))
        try await waitForPractice { model.screen.boardHint == .hidden }

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(model.screen.hintDescription == nil)
    }

    @Test
    func `an expired hint does not reappear on a later turn`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.rookCapture)

        // When
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(3))
        try await waitForPractice { model.screen.hintDescription == nil }

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(model.screen.hintDescription == nil)

        // When
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }
        for _ in model.board.session.replySteps {
            model.send(.replyLanded)
        }

        // Then
        #expect(model.board.session.playerMoveNumber == 2)
        #expect(model.screen.boardHint == .hidden)
        #expect(model.screen.hintDescription == nil)
    }

    @Test
    func `a manually hidden hint can reopen with its own three seconds`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.rookCapture)
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(2))

        // When
        model.screen.coach.hideHintTapped()

        // Then
        #expect(model.screen.boardHint == .hidden)

        // When
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(1.5))
        try await waitForPractice { model.clock.hasTimer(in: .seconds(1.5)) }

        // Then
        #expect(model.screen.boardHint == .origin(model.board.session.expectedPath[0]))

        // When
        model.screen.coach.hideHintTapped()
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }
        for _ in model.board.session.replySteps {
            model.send(.replyLanded)
        }

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(model.screen.hintDescription == nil)
    }

    @Test
    func `the final position stays marked after the last hint expires`() async throws {
        // Given
        let model = try await practice(PracticePuzzles.queenMate)
        model.screen.coachTapped()
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }

        // When
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }
        model.clock.advance(by: .seconds(3))

        // Then
        #expect(model.screen.boardHint == .result(Square(row: 4, column: 0)))
        #expect(model.screen.hintDescription == nil)
    }

    private func practice(_ puzzle: Puzzle) async throws -> LoadedPractice {
        try await loadPractice(puzzle: puzzle, progress: RecordingPracticeProgress(solvedToday: 0))
    }
}
