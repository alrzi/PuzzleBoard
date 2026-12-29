// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Practice hints and completion")
struct PuzzlePracticeTests {
    @Test
    func `changing puzzles disables moves and coaching until the request ends`() async throws {
        // Given
        let progress = FailingPracticeProgress()
        await progress.allowReads()
        let practice = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: progress)
        let controls = practice.screen.controls
        try #require(practice.screen.canRequestHint)
        try #require(practice.screen.buttons.canChangePuzzle)

        // When
        practice.screen.puzzleActionTapped(.skip)
        practice.screen.coachTapped()
        practice.send(.squareTapped(practice.board.session.expectedPath[0]))

        // Then
        #expect(!practice.screen.acceptsMoves)
        #expect(!practice.screen.canRequestHint)
        #expect(practice.screen.buttons.pendingAction == .skip)
        #expect(practice.screen.coach.mode == .off)
        #expect(practice.board.session.selected == nil)
        controls.reset()
        #expect(practice.screen.acceptsMoves)
        #expect(practice.screen.canRequestHint)
    }

    @Test
    func `a hint follows a multi-capture and ends before the next turn`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let model = try await loadPractice(puzzle: PracticePuzzles.multiCapture, progress: progress)
        let first = model.board.session.expectedPath

        // When
        model.screen.coachTapped()

        // Then
        #expect(model.screen.boardHint == .origin(first[0]))

        // When
        model.screen.coachTapped()
        model.send(.squareTapped(first[0]))
        model.send(.squareTapped(first[1]))

        // Then
        #expect(model.screen.boardHint == .route(Array(first.dropFirst())))

        // When
        model.screen.coach.hideHintTapped()
        model.screen.coachTapped()

        // Then
        #expect(model.board.session.selected == nil)
        #expect(model.screen.boardHint == .origin(first[1]))
        #expect(model.board.session.expectedPath == Array(first.dropFirst()))

        // When
        for landing in first.dropFirst(2) {
            model.send(.squareTapped(landing))
        }
        for _ in model.board.session.replySteps {
            model.send(.replyLanded)
        }

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(model.screen.hintDescription == nil)
        #expect(model.board.session.playerMoveNumber == 2)

        // When
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }

        // Then
        #expect(model.screen.boardHint == .hidden)
        #expect(!model.board.session.isComplete)
    }

    @Test
    func `finishing a puzzle only records it once even after reaching the daily goal`() async throws {
        // Given
        let initialCount = DailyTraining.goal - 2
        let progress = RecordingPracticeProgress(solvedToday: initialCount)
        let puzzles = [PracticePuzzles.queenMate, PracticePuzzles.discoveredMate, PracticePuzzles.rookCapture]
        for (index, puzzle) in puzzles.enumerated() {
            // When
            let model = try await loadPractice(puzzle: puzzle, progress: progress)
            for _ in 0..<model.board.session.playerMoveCount {
                for square in model.board.session.expectedPath {
                    model.send(.squareTapped(square))
                }
                for _ in model.board.session.replySteps {
                    model.send(.replyLanded)
                }
            }
            model.send(.squareTapped(Square(row: 0, column: 0)))
            #expect(await model.screen.preparePuzzleAction(.next))

            // Then
            #expect(model.board.session.isComplete)
            #expect(model.progress.today == initialCount + index + 1)
            #expect(progress.attempts[.chess]?.map(\.puzzleID) == puzzles.prefix(index + 1).map(\.id))
        }
    }
}
