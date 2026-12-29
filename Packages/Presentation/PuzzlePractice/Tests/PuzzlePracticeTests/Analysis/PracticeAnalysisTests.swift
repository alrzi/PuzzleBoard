// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

struct PracticeAnalysisTests {
    @Test
    func `only attacked and undefended pieces of both colors are marked`() {
        // Given
        let session = PuzzleSession(puzzle: PracticePuzzles.mutualAttack)

        // When
        let marked = session.hangingSquares

        // Then
        #expect(marked == [Square(row: 7, column: 0), Square(row: 1, column: 0)])
    }

    @Test
    func `analysis ignores safe pieces and updates after the reply`() async throws {
        // Given
        let game = try await loadPractice(
            puzzle: PracticePuzzles.rookCapture,
            progress: RecordingPracticeProgress(solvedToday: 0),
        )
        let board = game.board

        // When
        game.screen.coach.showsHanging.toggle()

        // Then
        let display = board.display(
            hint: game.screen.boardHint,
            acceptsMoves: game.screen.acceptsMoves,
            showsHanging: game.screen.coach.showsHanging,
        )
        #expect(display.hanging.isEmpty)
        #expect(game.screen.boardHint == .hidden)
        #expect(game.screen.coach.solveOutcome == .independent)

        // When
        for square in board.session.expectedPath {
            game.send(.squareTapped(square))
        }

        // Then
        let reply = board.display(hint: .hidden, acceptsMoves: game.screen.acceptsMoves, showsHanging: true)
        #expect(reply.hanging.isEmpty)

        // When
        game.send(.replyLanded)

        // Then
        #expect(board.session.hangingSquares == [Square(row: 1, column: 1)])
        game.screen.coach.showsHanging.toggle()
        #expect(!game.screen.coach.showsHanging)
    }

    @Test
    func `a solved example leaves the original selection and progress untouched`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let game = try await loadPractice(puzzle: PracticePuzzles.discoveredMate, progress: progress)
        let origin = try #require(game.board.session.expectedPath.first)
        game.send(.squareTapped(origin))

        // When
        game.screen.exampleTapped()
        await game.screen.exampleTaskStarted()
        guard case let .playing(example) = game.screen.example else {
            Issue.record("Expected an example board")
            return
        }
        game.screen.puzzleActionTapped(.skip)
        game.send(.squareTapped(origin))
        for square in example.session.expectedPath {
            _ = example.handle(.squareTapped(square), acceptsMoves: example.acceptsMoves)
        }
        game.screen.returnToPuzzle()
        await game.screen.journal.flush()

        // Then
        #expect(example !== game.board)
        #expect(example.isComplete)
        #expect(game.screen.state.board === game.board)
        #expect(game.board.session.selected == origin)
        #expect(game.screen.controls.request == nil)
        #expect(game.screen.acceptsMoves)
        #expect(progress.attempts.isEmpty)
        #expect(game.screen.coach.solveOutcome == .independent)
    }

    @Test
    func `draughts has no chess analysis`() async throws {
        // Given
        let game = try await loadPractice(
            puzzle: PracticePuzzles.multiCapture,
            progress: RecordingPracticeProgress(solvedToday: 0),
        )

        // When
        game.screen.exampleTapped()

        // Then
        #expect(game.screen.example == nil)
        #expect(game.board.session.hangingSquares.isEmpty)
    }
}
