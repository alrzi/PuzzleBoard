// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Replaying a completed puzzle")
struct PracticeReplayTests {
    @Test
    func `replaying restores the starting position and only records the original solve`() async throws {
        // Given
        let store = FailingPracticeProgress()
        await store.allowReads()
        let model = try await loadedModel(store: store)
        let pieces = model.board.session.pieces
        let path = model.board.session.expectedPath
        model.screen.coachTapped()
        for square in path {
            model.send(.squareTapped(square))
        }
        model.screen.replayTapped()
        try #require(model.board.isComplete)
        try #require(await model.progress.completionSaved())
        model.send(.historyStepTapped(.backward))

        // When
        model.screen.replayTapped()

        // Then
        #expect(model.board.session.pieces == pieces)
        #expect(model.board.session.expectedPath == path)
        #expect(!model.board.session.canStepBackward)
        #expect(!model.board.session.canStepForward)
        #expect(model.board.session.mistakeCount == 0)
        #expect(model.board.feedback.isInitial)
        #expect(model.screen.acceptsMoves)
        #expect(model.screen.coach.solveOutcome == .independent)

        // When
        for _ in 0..<2 {
            for square in path {
                model.send(.squareTapped(square))
            }
            try #require(model.board.isComplete)
            try #require(await model.screen.preparePuzzleAction(.next))
            model.screen.replayTapped()
        }

        // Then
        #expect(await store.outcomes == [.hinted])
    }

    @Test(arguments: [PracticePuzzleAction.skip, .harder])
    func `leaving an unfinished replay does not record a skip`(action: PracticePuzzleAction) async throws {
        // Given
        let store = FailingPracticeProgress()
        await store.allowReads()
        let model = try await loadedModel(store: store)
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }
        try #require(await model.progress.completionSaved())
        model.screen.replayTapped()
        let origin = try #require(model.board.session.expectedPath.first)
        model.send(.squareTapped(origin))

        // When
        model.screen.replayTapped()
        #expect(model.board.session.selected == origin)
        let canLeave = await model.screen.preparePuzzleAction(action)

        // Then
        #expect(canLeave)
        #expect(await store.outcomes == [.independent])
    }

    private func loadedModel(store: FailingPracticeProgress) async throws -> LoadedPractice {
        try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: store)
    }
}
