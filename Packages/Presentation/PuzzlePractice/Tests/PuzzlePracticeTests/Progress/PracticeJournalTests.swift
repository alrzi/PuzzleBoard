// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI
@testable import PuzzlePractice
import Testing

@Suite("Practice event journal")
struct PracticeJournalTests {
    @Test
    func `the journal keeps accepting actions after cancellation without reporting it`() async {
        // Given
        let logger = PracticeLoggerSpy()
        let progress = FailingPracticeProgress()
        let journal = PracticeJournal(progress: progress, logger: logger)

        // When
        journal.start(PracticePuzzles.queenMate, difficulty: .standard, replay: false)
        journal.record(.reveal(number: 730))
        journal.record(.hint(number: 731))
        await journal.flush()

        // Then
        #expect(await progress.recordedHint)
        #expect(logger.entries.isEmpty)
    }

    @Test
    func `moves hints replay and history retain order without duplicating the daily score`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let game = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: progress)
        let path = game.board.session.expectedPath

        // When
        game.send(.squareTapped(Square(row: 0, column: 0)))
        game.send(.squareTapped(path[0]))
        game.send(.squareTapped(Square(row: 0, column: 0)))
        game.screen.coachTapped()
        game.screen.coachTapped()
        game.screen.coachTapped()
        for square in path {
            game.send(.squareTapped(square))
        }
        try #require(await game.progress.completionSaved())
        game.send(.historyStepTapped(.backward))
        game.send(.historyStepTapped(.forward))
        game.screen.replayTapped()
        for square in path {
            game.send(.squareTapped(square))
        }
        await game.screen.journal.flush()

        // Then
        let events = progress.events
        try #require(events.count == 11)
        guard case .started = events[0].action,
              case let .move(wrong) = events[1].action,
              case .hint(number: 1) = events[2].action,
              case .reveal(number: 1) = events[3].action,
              case let .move(correct) = events[4].action,
              case .solved(.revealed) = events[5].action,
              case .history(.backward) = events[6].action,
              case .history(.forward) = events[7].action,
              case .started = events[8].action,
              case .solved(.independent) = events[10].action
        else {
            Issue.record("Missing or reordered practice events")
            return
        }
        #expect(wrong.result == .mistake)
        #expect(wrong.from == path[0])
        #expect(correct.result == .correct)
        #expect(correct.to == path[1])
        #expect(events[5].mistakes == 1)
        #expect(events[10].mistakes == 0)
        #expect(events[8].run.isReplay)
        #expect(events[0].run.id != events[8].run.id)
        #expect(Set(events.map(\.sessionID)).count == 1)
        #expect(progress.attempts[.chess]?.count == 1)
    }

    @Test
    func `a multi capture counts once and the automatic reply has no decision time`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let game = try await loadPractice(puzzle: PracticePuzzles.multiCapture, progress: progress)

        // When
        for square in game.board.session.expectedPath {
            game.send(.squareTapped(square))
        }
        game.send(.replyLanded)
        game.screen.journal.activityChanged(false)
        game.screen.journal.activityChanged(false)
        game.screen.journal.activityChanged(true)
        game.screen.journal.screenDidDisappear()
        await game.screen.journal.flush()

        // Then
        let events = progress.events
        let moves = events.compactMap { event -> TrainingEvent.Move.Result? in
            guard case let .move(move) = event.action else {
                return nil
            }
            return move.result
        }
        #expect(moves == [.jump, .correct, .reply])
        #expect(events.compactMap(\.thinkingSeconds).count == 1)
        try #require(events.count == 7)
        guard case .paused = events[4].action, case .resumed = events[5].action, case .exited = events[6].action else {
            Issue.record("Missing lifecycle events")
            return
        }
        #expect(progress.attempts.isEmpty)
    }

    @Test
    func `returning to the same puzzle starts a new visit only after leaving the screen`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let game = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: progress)
        let journal = game.screen.journal

        // When
        journal.activityChanged(false)
        journal.activityChanged(true)
        journal.screenDidDisappear()
        journal.screenDidDisappear()
        journal.activityChanged(true)
        await journal.flush()

        // Then
        let events = progress.events
        try #require(events.count == 5)
        #expect(Set(events.map(\.run.id)).count == 1)
        #expect(events[0].sessionID == events[2].sessionID)
        #expect(events[3].sessionID != events[4].sessionID)
        #expect(events[3].activeSeconds == events[4].activeSeconds)
        #expect(events[4].sessionSeconds == 0)
    }

    @Test
    func `switching difficulty starts another run in the same session`() async throws {
        // Given
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let game = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: progress)
        try #require(await game.screen.preparePuzzleAction(.harder))

        // When
        game.screen.puzzleActionDidPrepare(.harder, from: ObjectIdentifier(game.board))
        await game.screen.screenLoadTaskStarted()
        await game.screen.journal.flush()

        // Then
        let events = progress.events
        try #require(events.count == 4)
        guard case .skipped = events[1].action, case let .selection(selection) = events[2].action else {
            Issue.record("Lost the reason for changing puzzles")
            return
        }
        #expect(selection.difficulty == .harder)
        #expect(selection.theme == nil)
        #expect(events[3].run.difficulty == .harder)
        #expect(events[3].sessionID == events[0].sessionID)
        #expect(events[3].run.id != events[0].run.id)
    }
}
