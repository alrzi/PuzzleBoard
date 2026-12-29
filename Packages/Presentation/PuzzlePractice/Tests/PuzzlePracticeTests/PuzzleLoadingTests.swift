// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzlePractice
import Testing

@Suite("Practice puzzle loading")
struct PuzzleLoadingTests {
    @Test
    func `keeping the board alive does not keep the screen or its other models alive`() async throws {
        // Given
        let puzzle = PracticePuzzles.queenMate
        let store = FailingPracticeProgress()
        await store.allowReads()
        var practice: LoadedPractice? = try await loadPractice(puzzle: puzzle, progress: store)
        let board = try #require(practice?.board)
        weak let screen = practice?.screen
        weak let controls = practice?.screen.controls
        weak let coach = practice?.screen.coach
        weak let onboarding = practice?.screen.onboarding
        weak let progress = practice?.progress
        try #require(practice?.screen.acceptsMoves == true)

        // When
        defer { withExtendedLifetime(board) {} }
        practice = nil

        // Then
        #expect(screen == nil)
        #expect(controls == nil)
        #expect(coach == nil)
        #expect(onboarding == nil)
        #expect(progress == nil)
    }

    @Test
    func `events from another board cannot change the current selection`() async throws {
        // Given
        let store = FailingPracticeProgress()
        await store.allowReads()
        let practice = try await loadPractice(puzzle: PracticePuzzles.queenMate, progress: store)
        let other = PracticeBoardModel(puzzle: practice.board.puzzle)
        let square = try #require(practice.board.session.expectedPath.first)
        try #require(practice.screen.acceptsMoves)

        // When
        practice.screen.boardEventReceived(.squareTapped(square), from: ObjectIdentifier(other))

        // Then
        #expect(practice.board.session.selected == nil)
        practice.send(.squareTapped(square))
        #expect(practice.board.session.selected == square)
    }

    @Test
    func `retry keeps the chosen difficulty and theme and any theme clears both`() async {
        // Given
        let plan = PracticePlanStub()

        // When
        let model = practice(plan: plan)

        // Then
        #expect(await plan.calls.isEmpty)

        // When
        await model.screenLoadTaskStarted()

        // Then
        guard case .failure = model.state else {
            Issue.record("Expected a retry after a read error")
            return
        }

        // When
        model.retryTapped(.same)
        await model.screenLoadTaskStarted()

        // Then
        guard case .unavailableTheme = model.state else {
            Issue.record("An empty theme should offer other puzzles")
            return
        }

        // When
        model.retryTapped(.anyTheme)
        await model.screenLoadTaskStarted()

        // Then
        guard case .exhausted = model.state else {
            Issue.record("The unfiltered track should be exhausted")
            return
        }
        let calls = await plan.calls
        #expect(calls.map(\.discipline) == [.chess, .chess, .chess])
        #expect(calls.map(\.difficulty) == [.harder, .harder, .standard])
        #expect(calls.map(\.theme) == [.fork, .fork, nil])
    }

    @Test(.timeLimit(.minutes(1)))
    func `a cancelled lookup cannot replace a later attempt`() async throws {
        // Given
        let plan = SuspendedPracticePlan()
        let model = practice(plan: plan)
        var arrivals = plan.requests.stream.makeAsyncIterator()

        // When
        let first = Task { await model.screenLoadTaskStarted() }
        let earlier = try #require(await arrivals.next())
        first.cancel()
        let second = Task { await model.screenLoadTaskStarted() }
        let later = try #require(await arrivals.next())
        later.resume(returning: nil)
        await second.value
        earlier.resume(throwing: CocoaError(.fileReadUnknown))
        await first.value

        // Then
        guard case .unavailableTheme = model.state else {
            Issue.record("The earlier failure must not replace the newer result")
            return
        }
    }

    private func practice(plan: any TrainingPlan) -> PuzzlePracticeViewModel {
        let logger = PracticeLoggerSpy()
        let progress = FailingPracticeProgress()
        let subviews = PuzzlePracticeSubviewsFactory(
            logger: logger,
            progress: progress,
            onboarding: StubPracticeOnboarding(),
            clock: ContinuousClock(),
        )
        let factory = PuzzlePracticeFactory(
            plan: plan,
            logger: logger,
            progress: progress,
            runs: TrainingRuns(),
            subviewsFactory: subviews,
        )
        return factory.viewModel(mode: .single(discipline: .chess, difficulty: .harder, theme: .fork))
    }
}

private actor SuspendedPracticePlan: TrainingPlan {
    func easierExample(for _: Puzzle) -> Puzzle? {
        nil
    }

    func next(in run: TrainingSeriesRun) async throws -> Puzzle? {
        try await next(in: run.series.discipline, difficulty: run.series.difficulty, theme: run.currentTheme)
    }

    let requests = AsyncStream<CheckedContinuation<Puzzle?, any Error>>.makeStream()

    func next(in _: Discipline, difficulty _: TrainingDifficulty, theme _: TrainingTheme?) async throws -> Puzzle? {
        try await withCheckedThrowingContinuation { continuation in
            requests.continuation.yield(continuation)
        }
    }
}
