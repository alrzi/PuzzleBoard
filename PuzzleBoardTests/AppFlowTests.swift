// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Appearance
@testable import Domain
import Foundation
import Observation
@testable import PuzzleBoard
@testable import PuzzleData
@testable import PuzzlePractice
import StatisticsAssistant
import Testing
import TrainingHome
import TrainingSetup

@Suite("Training navigation")
struct AppFlowTests {
    private let calendar = Calendar.autoupdatingCurrent

    @Test(arguments: [true, false])
    func `tapping text or voice opens just one chat route`(voice: Bool) throws {
        // Given
        let flow = try makeAppearanceFlow()
        flow.navigation?.path.removeLast()

        // When
        if voice {
            flow.homeVoiceTapped()
        }
        else {
            flow.homeInputTapped()
        }
        flow.homeInputTapped()
        flow.homeVoiceTapped()

        // Then
        #expect(flow.navigation?.path == [.assistant])
        flow.assistantDoneTapped()
        #expect(flow.navigation?.path.isEmpty == true)
    }

    @Test
    func `chess opens first and the chat button goes straight to chat`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        #expect(flow.navigation?.path == [.practice(.chess)])
        flow.homeChatTapped()
        #expect(flow.navigation?.path == [.practice(.chess)])
        flow.navigation?.path.removeLast()

        // When
        flow.homeChatTapped()
        flow.homeChatTapped()

        // Then
        #expect(flow.navigation?.path == [.assistant])
        weak var assistant: StatisticsAssistantViewModel?
        if case let .assistant(model) = flow.currentRouteModel {
            assistant = model
        }
        #expect(assistant != nil)

        // When
        flow.assistantDoneTapped()

        // Then
        #expect(assistant == nil)
        #expect(flow.navigation?.path.isEmpty == true)
        #expect(flow.model(for: .assistant) == nil)
    }

    @Test
    func `appearance model belongs to a single presentation`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        flow.appearanceTapped()
        #expect(flow.appearance == nil)
        flow.navigation?.path.removeLast()

        // When
        flow.appearanceTapped()
        weak var presented = flow.appearance
        try #require(presented != nil)
        flow.appearanceTapped()

        // Then
        #expect(flow.appearance === presented)

        // When
        flow.appearanceDismissed()

        // Then
        #expect(presented == nil)

        // When
        flow.appearanceTapped()
        presented = flow.appearance
        try #require(presented != nil)
        flow.appearanceDismissed()

        // Then
        #expect(presented == nil)
    }

    @Test
    func `home actions wait until settings are dismissed`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        let container = AppFlowContainer(flow: flow)
        flow.navigation?.path.removeLast()
        flow.appearanceTapped()
        let settings = try #require(flow.appearance)

        // When
        flow.disciplineSelected(.chess)

        // Then
        #expect(flow.navigation == nil)

        // When
        flow.homeChatTapped()

        // Then
        #expect(container.navigationPath.wrappedValue.isEmpty)
        #expect(flow.appearance === settings)

        // When
        container.navigationPath.wrappedValue = [.assistant]

        // Then
        #expect(container.navigationPath.wrappedValue.isEmpty)

        // When
        flow.appearanceDismissed()
        flow.homeChatTapped()
        flow.appearanceTapped()

        // Then
        #expect(container.navigationPath.wrappedValue == [.assistant])
        #expect(flow.appearance == nil)

        // When
        container.navigationPath.wrappedValue.removeLast()
        flow.disciplineSelected(.chess)
        flow.appearanceTapped()

        // Then
        #expect(flow.navigation?.path == [.practice(.chess)])
        #expect(flow.appearance == nil)
    }

    @Test
    func `a navigation binding belongs to the presentation that created it`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        flow.navigation?.path.removeLast()
        let oldPath = AppFlowContainer(flow: flow).navigationPath
        flow.appearanceTapped()
        flow.appearanceDismissed()
        flow.homeChatTapped()

        // When
        oldPath.wrappedValue = []

        // Then
        #expect(flow.navigation?.path == [.assistant])
    }

    @Test(.timeLimit(.minutes(1)))
    func `the container and settings observe the same appearance selection`() async throws {
        // Given
        let flow = try makeAppearanceFlow()
        flow.navigation?.path.removeLast()
        flow.appearanceTapped()
        let settings = try #require(flow.appearance)
        let containerTask = Task { await flow.appearanceObservationStarted() }
        let settingsTask = Task { await settings.screenLoadTaskStarted() }
        defer {
            containerTask.cancel()
            settingsTask.cancel()
        }

        // When
        settings.themeSelected(.plum)

        // Then
        let expected = BoardAppearance(theme: .plum, accentOverride: nil, playerPieceSet: .classic)
        let updates = Observations { [flow.boardAppearance, settings.appearance] }
        let displayed = await updates.first { @Sendable in $0 == [expected, expected] }
        #expect(displayed == [expected, expected])
    }

    @Test
    func `reaching the daily goal leads straight to the next puzzle`() async throws {
        // Given
        let catalog = try makePuzzleCatalog()
        let progress = try TrainingProgress.inMemory()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress)
        let flow = makeFlow(plan: plan, puzzleCatalog: catalog, progress: progress)
        for index in 0..<(DailyTraining.goal - 1) {
            let puzzle = try #require(try await plan.next(in: index.isMultiple(of: 2) ? .russian : .international))
            try await progress.record(puzzle, result: .init(outcome: .independent, mistakeCount: 0, date: .now))
        }
        let practice = try activePractice(in: flow)
        await practice.screenLoadTaskStarted()
        let current = try board(in: practice)

        // When
        try await progressAppeared(in: practice)
        solve(current, in: practice)
        try #require(await practice.preparePuzzleAction(.next))
        practice.puzzleActionDidPrepare(.next, from: ObjectIdentifier(current))
        guard case let .replacing(visible, _) = practice.state, visible === current else {
            Issue.record("The solved board should stay visible until the next puzzle is ready")
            return
        }
        await practice.screenLoadTaskStarted()

        // Then
        let next = try board(in: practice)
        #expect(try activePractice(in: flow) === practice)
        #expect(flow.navigation?.path == [.practice(.chess)])
        #expect(next.puzzle.id != current.puzzle.id)
        #expect(next.puzzle.discipline == .chess)
        #expect(try await progress.count(on: .now, calendar: calendar) == DailyTraining.goal)
    }

    @Test
    func `requesting a harder puzzle skips without scoring and switching games preserves the new draft`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let catalog = try makePuzzleCatalog()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress)
        let flow = makeFlow(plan: plan, puzzleCatalog: catalog, progress: progress)
        let practice = try activePractice(in: flow)
        await practice.screenLoadTaskStarted()
        let first = try board(in: practice)

        // When
        #expect(try await progress.currentPuzzleID(in: .chess) == nil)
        try await progressAppeared(in: practice)
        let firstID = ObjectIdentifier(first)
        try #require(await practice.preparePuzzleAction(.harder))
        practice.puzzleActionDidPrepare(.harder, from: firstID)
        let attempt = practice.loadAttempt
        practice.puzzleActionDidPrepare(.harder, from: firstID)
        #expect(practice.loadAttempt == attempt)
        let square = try #require(first.session.expectedPath.first)
        practice.boardEventReceived(.squareTapped(square), from: firstID)
        #expect(first.session.selected == nil)
        await practice.screenLoadTaskStarted()

        // Then
        let harder = try board(in: practice)
        practice.puzzleActionDidPrepare(.next, from: firstID)
        #expect(try board(in: practice) === harder)
        try await progressAppeared(in: practice)
        #expect(try await progress.currentPuzzleID(in: .chess) == harder.puzzle.id)
        #expect(harder.puzzle.id != first.puzzle.id)
        #expect(harder.puzzle.difficulty > first.puzzle.difficulty)
        #expect(try await progress.count(on: .now, calendar: calendar) == 0)

        // When
        flow.navigation?.path.removeLast()
        flow.disciplineSelected(.international)
        let international = try activePractice(in: flow)
        await international.screenLoadTaskStarted()
        flow.navigation?.path.removeLast()
        flow.disciplineSelected(.chess)

        // Then
        let resumed = try activePractice(in: flow)
        await resumed.screenLoadTaskStarted()
        #expect(try board(in: resumed) === harder)

        // When
        let reopened = makeFlow(
            plan: DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress),
            puzzleCatalog: catalog,
            progress: progress,
        )
        let restoredPractice = try activePractice(in: reopened)
        await restoredPractice.screenLoadTaskStarted()

        // Then
        let restored = try board(in: restoredPractice)
        #expect(restored.puzzle.id == harder.puzzle.id)
    }

    @Test
    func `asking in chat preserves an unfinished puzzle`() async throws {
        // Given
        let catalog = try makePuzzleCatalog()
        let progress = try TrainingProgress.inMemory()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress)
        let flow = makeFlow(plan: plan, puzzleCatalog: catalog, progress: progress)
        let practice = try activePractice(in: flow)
        await practice.screenLoadTaskStarted()
        let draft = try board(in: practice)
        try await progressAppeared(in: practice)
        let start = try #require(draft.session.expectedPath.first)
        practice.boardEventReceived(.squareTapped(start), from: ObjectIdentifier(draft))
        #expect(flow.navigation?.path == [.practice(.chess)])
        flow.navigation?.path.removeLast()
        #expect(flow.model(for: .practice(.chess)) == nil)

        // When
        flow.homeChatTapped()

        // Then
        guard case .assistant = flow.currentRouteModel else {
            Issue.record("Expected chat")
            return
        }
        #expect(flow.navigation?.path == [.assistant])

        // When
        flow.assistantDoneTapped()
        #expect(flow.model(for: .assistant) == nil)
        flow.appearanceTapped()
        flow.appearanceDismissed()
        flow.disciplineSelected(.chess)

        // Then
        let resumedPractice = try activePractice(in: flow)
        let resumed = try board(in: resumedPractice)
        #expect(resumed === draft)
        #expect(resumed.session.selected == start)
    }

    @Test
    func `leaving during a lookup ignores events from the previous screen`() async throws {
        // Given
        let flow = try makeAppearanceFlow()
        let first = try activePractice(in: flow)
        guard case .loading = first.state else {
            Issue.record("Expected a practice route before fetching the puzzle")
            return
        }

        // When
        flow.navigation?.path.removeLast()
        flow.disciplineSelected(.russian)
        let second = try activePractice(in: flow)
        await first.screenLoadTaskStarted()
        let stale = flow.training.trackExhausted(from: ObjectIdentifier(first))

        // Then
        #expect(stale == nil)
        #expect(flow.navigation?.path == [.practice(.russian)])
        #expect(try activePractice(in: flow) === second)

        // When
        flow.navigation?.path.removeLast()
        flow.homeChatTapped()
        let inactive = flow.training.trackExhausted(from: ObjectIdentifier(second))

        // Then
        #expect(inactive == nil)
        #expect(flow.navigation?.path == [.assistant])
    }

    @Test(arguments: [true, false])
    func `only an exhausted track returns home`(fails: Bool) async throws {
        // Given
        let catalog = try makePuzzleCatalog()
        let progress = try TrainingProgress.inMemory()
        let result: Result<Puzzle?, CocoaError> = fails ? .failure(CocoaError(.fileReadCorruptFile)) : .success(nil)
        let flow = makeFlow(plan: StubTrainingPlan(result: result), puzzleCatalog: catalog, progress: progress)
        let practice = try activePractice(in: flow)

        // When
        await practice.screenLoadTaskStarted()

        // Then
        switch (fails, practice.state) {
        case (true, .failure):
            #expect(try activePractice(in: flow) === practice)
            practice.retryTapped(.same)
            await practice.screenLoadTaskStarted()
            #expect(flow.navigation?.path == [.practice(.chess)])

        case (false, .exhausted):
            let event = try #require(flow.training.trackExhausted(from: ObjectIdentifier(practice)))
            flow.trainingEventReceived(event)
            #expect(flow.navigation?.path.isEmpty == true)

        default:
            Issue.record("Expected a retry on error and a return home for an exhausted track")
        }
    }

    @Test
    func `harder preserves the slot and skipping advances with the new level until results`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let catalog = try makePuzzleCatalog()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress)
        let flow = makeFlow(plan: plan, puzzleCatalog: catalog, progress: progress)
        let series = try #require(TrainingSeries(
            discipline: .chess,
            themes: [.fork, .pin],
            length: 5,
            difficulty: .standard,
        ))
        try flow.training.themesTapped(from: ObjectIdentifier(activePractice(in: flow)))
        let setup = try #require(flow.training.setup)
        flow.training.seriesStarted(series, from: setup.id)
        let practice = try activePractice(in: flow)
        await practice.screenLoadTaskStarted()
        try await progressAppeared(in: practice)
        let initial = try board(in: practice)

        // When
        try #require(await practice.preparePuzzleAction(.harder))
        practice.puzzleActionDidPrepare(.harder, from: ObjectIdentifier(initial))
        await practice.screenLoadTaskStarted()
        let harder = try board(in: practice)

        // Then
        #expect(harder.puzzle.difficulty > initial.puzzle.difficulty)
        #expect(harder.puzzle.theme == .fork)
        #expect(practice.run?.entries.isEmpty == true)
        #expect(practice.run?.canIncrease == false)

        // When
        for index in 0..<5 {
            let current = try board(in: practice)
            #expect(current.puzzle.theme == series.themes[index % 2])
            #expect(practice.run?.series.difficulty == .harder)
            try await progressAppeared(in: practice)
            try #require(await practice.preparePuzzleAction(.skip))
            practice.puzzleActionDidPrepare(.skip, from: ObjectIdentifier(current))
            await practice.screenLoadTaskStarted()
        }
        flow.training.seriesFinished(from: ObjectIdentifier(practice))

        // Then
        let results = try #require(flow.training.setup)
        #expect(practice.run?.isFinished == true)
        flow.training.reviewTapped(from: results.id)
        let review = try activePractice(in: flow)
        await review.screenLoadTaskStarted()
        #expect(review.run?.isReview == true)
        #expect(try board(in: review).puzzle.id == harder.puzzle.id)
    }
}
