// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
@testable import PuzzlePractice
import Testing

struct LoadedPractice {
    let clock: PracticeTestClock
    let screen: PuzzlePracticeViewModel
    let board: PracticeBoardModel
    let progress: PracticeProgressModel

    func send(_ input: PracticeBoardModel.Input) {
        screen.boardEventReceived(input, from: ObjectIdentifier(board))
    }
}

func loadPractice(puzzle: Puzzle, progress: any PracticeProgressManaging) async throws -> LoadedPractice {
    let clock = PracticeTestClock()
    let logger = PracticeLoggerSpy()
    let factory = PuzzlePracticeFactory(
        plan: FixedPuzzlePlan(puzzle: puzzle),
        logger: logger,
        progress: progress,
        runs: TrainingRuns(),
        subviewsFactory: PuzzlePracticeSubviewsFactory(
            logger: logger,
            progress: progress,
            onboarding: StubPracticeOnboarding(),
            clock: clock,
        ),
    )
    let practice = factory.viewModel(mode: .single(discipline: puzzle.discipline, difficulty: .standard, theme: nil))
    await practice.screenLoadTaskStarted()
    let loaded: LoadedPractice? = if case let .playing(board, progress) = practice.state {
        LoadedPractice(clock: clock, screen: practice, board: board, progress: progress)
    }
    else {
        nil
    }
    let result = try #require(loaded)
    result.screen.onboarding.screenDidAppear()
    await result.progress.screenDidAppear()
    return result
}

private struct FixedPuzzlePlan: TrainingPlan {
    func easierExample(for _: Puzzle) -> Puzzle? {
        PracticePuzzles.queenMate
    }

    func next(in run: TrainingSeriesRun) async throws -> Puzzle? {
        try await next(in: run.series.discipline, difficulty: run.series.difficulty, theme: run.currentTheme)
    }

    let puzzle: Puzzle

    func next(in _: Discipline, difficulty _: TrainingDifficulty, theme _: TrainingTheme?) async throws -> Puzzle? {
        puzzle
    }
}
