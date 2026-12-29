// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzlePractice
import Testing

@Suite("Daily goal and adaptive practice feedback")
struct AdaptivePracticeTests {
    @Test(arguments: [0, 2, 3, 4])
    func `only wrong moves after selecting a piece count towards the submitted mistakes`(mistakes: Int) async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let puzzle = PracticePuzzles.queenMate
        let model = try await loadPractice(puzzle: puzzle, progress: progress)
        let route = model.board.session.expectedPath
        let origin = try #require(route.first)
        let wrong = try #require(model.board.session.pieces.first { square, piece in
            piece.isWhite != puzzle.whiteToMove && !route.contains(square)
        }?.key)

        // When
        for _ in 0..<3 {
            model.send(.squareTapped(wrong))
        }
        model.send(.squareTapped(origin))
        for _ in 0..<mistakes {
            model.send(.squareTapped(wrong))
            #expect(model.board.feedbackMessage == String(localized: .feedbackIncorrect))
        }
        for square in route.dropFirst() {
            model.send(.squareTapped(square))
        }
        try #require(await model.screen.preparePuzzleAction(.next))

        // Then
        #expect(model.progress.today == 1)
        #expect(progress.attempts[.chess, default: []].map(\.mistakeCount) == [mistakes])
    }

    @Test
    func `reaching the daily goal keeps the result and offers free practice`() async throws {
        // Given
        let inRussian = PracticeTestLanguage.isRussian
        let progress = RecordingPracticeProgress(solvedToday: DailyTraining.goal - 1)
        let puzzle = PracticePuzzles.queenMate
        let model = try await loadPractice(puzzle: puzzle, progress: progress)

        // When
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }
        #expect(await model.screen.preparePuzzleAction(.next))

        // Then
        #expect(model.board.isComplete)
        #expect(model.board.session.completion != nil)
        #expect(model.progress.reachedGoalHere)
        #expect(model.progress.dailyTitle == (inRussian ? "Цель дня выполнена" : "Daily goal reached"))
        #expect(progress.attempts[.chess, default: []].map(\.outcome) == [.independent])

        // When
        let free = try await loadPractice(puzzle: PracticePuzzles.discoveredMate, progress: progress)

        // Then
        #expect(free.progress.isFreePractice)
        #expect(free.progress.dailyTitle == (inRussian ? "Свободная игра" : "Free practice"))

        // When
        let replay = try await loadPractice(puzzle: puzzle, progress: progress)
        for square in replay.board.session.expectedPath {
            replay.send(.squareTapped(square))
        }
        #expect(await replay.screen.preparePuzzleAction(.next))

        // Then
        #expect(replay.board.isComplete)
        #expect(!replay.progress.reachedGoalHere)
        #expect(replay.progress.today == DailyTraining.goal)
    }

    @Test
    func `an expired route remains the strongest help even if a later hint is weaker`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let puzzle = PracticePuzzles.queenMate
        let model = try await loadPractice(puzzle: puzzle, progress: progress)
        model.screen.coachTapped()
        model.screen.coachTapped()

        // When
        try await waitForPractice { model.clock.hasTimer(in: .seconds(3)) }
        model.clock.advance(by: .seconds(3))
        try await waitForPractice { model.screen.hintDescription == nil }

        // Then
        #expect(model.screen.hintDescription == nil)

        // When
        model.screen.coachTapped()
        model.screen.coach.hideHintTapped()
        for square in model.board.session.expectedPath {
            model.send(.squareTapped(square))
        }

        #expect(await model.screen.preparePuzzleAction(.next))

        // Then
        #expect(progress.attempts[.chess, default: []].map(\.outcome) == [.revealed])
        #expect(model.progress.today == 1)
    }

    @Test
    func `changing an unfinished puzzle records one skip and leaves the daily goal alone`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let puzzle = PracticePuzzles.queenMate
        let model = try await loadPractice(puzzle: puzzle, progress: progress)
        model.screen.coachTapped()

        // When
        let first = await model.screen.preparePuzzleAction(.skip)
        let duplicate = await model.screen.preparePuzzleAction(.skip)

        // Then
        #expect(first)
        #expect(!duplicate)
        #expect(progress.attempts[.chess, default: []].map(\.outcome) == [.skipped])
        #expect(model.progress.today == 0)
        #expect(!model.progress.isFreePractice)
        #expect(model.screen.hintDescription == nil)
    }
}
