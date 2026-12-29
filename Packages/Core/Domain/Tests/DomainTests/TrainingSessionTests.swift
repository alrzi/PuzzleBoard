// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

@Suite("Active puzzle time")
struct TrainingSessionTests {
    @Test
    func `background and computer replies pause the decision clock without resetting it`() throws {
        // Given
        var session = TrainingSession()
        let puzzle = makePuzzle()
        let start = session.start(puzzle, difficulty: .standard, replay: false)
        let now = ContinuousClock.now

        // When
        let pauseEvent = session.record(.paused, at: now)

        // Then
        let pause = try #require(pauseEvent)

        // When
        let duplicatePause = session.record(.paused, at: now + .seconds(1))

        // Then
        #expect(duplicatePause == nil)

        // When
        let resumedEvent = session.record(.resumed, at: now + .seconds(600))

        // Then
        let resumed = try #require(resumedEvent)
        #expect(resumed.activeSeconds == pause.activeSeconds)

        // When
        let firstEvent = session.record(move(.correct), at: now + .seconds(604))

        // Then
        let first = try #require(firstEvent)
        #expect(first.thinkingSeconds == first.activeSeconds)

        // When
        let replyEvent = session.record(move(.reply), at: now + .seconds(610))

        // Then
        let reply = try #require(replyEvent)
        #expect(reply.activeSeconds == first.activeSeconds)
        let mistakeEvent = session.record(move(.mistake), at: now + .seconds(612))
        let mistake = try #require(mistakeEvent)
        #expect(mistake.thinkingSeconds == 2)
        #expect(mistake.mistakes == 1)
        let endEvent = session.record(.skipped, at: now + .seconds(616))
        let end = try #require(endEvent)
        #expect(abs(end.activeSeconds - pause.activeSeconds - 10) < 0.0001)
        let duplicateSkip = session.record(.skipped, at: now + .seconds(617))
        #expect(duplicateSkip == nil)
        let next = session.start(puzzle, difficulty: .harder, replay: false)
        #expect(next.activeSeconds == 0)
        #expect(next.sessionSeconds == end.activeSeconds)
        #expect(next.sessionID == start.sessionID)
        #expect(next.run.id != start.run.id)
        #expect(TrainingSession().id != session.id)
    }

    @Test
    func `resuming after exit starts a new visit and keeps the unfinished puzzle clock`() throws {
        // Given
        var session = TrainingSession()
        let start = session.start(makePuzzle(), difficulty: .standard, replay: false)
        let now = ContinuousClock.now
        let exitEvent = session.record(.exited, at: now + .seconds(3))
        let exit = try #require(exitEvent)

        // When
        let resumeEvent = session.record(.resumed, at: now + .seconds(60))
        let resumed = try #require(resumeEvent)
        let moveEvent = session.record(move(.correct), at: now + .seconds(62))
        let decision = try #require(moveEvent)

        // Then
        #expect(resumed.sessionID != start.sessionID)
        #expect(resumed.run.id == start.run.id)
        #expect(resumed.activeSeconds == exit.activeSeconds)
        #expect(resumed.sessionSeconds == 0)
        #expect(decision.sessionSeconds == 2)
        #expect(decision.thinkingSeconds == decision.activeSeconds)
    }

    private func makePuzzle() -> Puzzle {
        Puzzle(
            id: "test",
            discipline: .chess,
            difficulty: 800,
            whiteToMove: true,
            position: PuzzlePosition(pieces: [:], castlingRooks: [], enPassant: nil),
            solution: [],
            objective: .completeLine,
            theme: .attack,
        )
    }

    private func move(_ result: TrainingEvent.Move.Result) -> TrainingEvent.Action {
        .move(TrainingEvent.Move(
            number: 1,
            from: Square(row: 0, column: 0),
            to: Square(row: 0, column: 1),
            piece: .rook,
            promotion: nil,
            result: result,
        ))
    }
}
