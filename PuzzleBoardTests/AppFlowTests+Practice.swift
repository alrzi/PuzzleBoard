// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleBoard
@testable import PuzzleData
@testable import PuzzlePractice
import SwiftUI
import Testing
import UIKit

extension AppFlowTests {
    @Test
    func `a repeated completion event cannot close a reopened practice`() async throws {
        // Given
        let flow = try makeAppearanceFlow()
        let first = try activePractice(in: flow)
        await first.screenLoadTaskStarted()
        let event = try #require(flow.training.trackExhausted(from: ObjectIdentifier(first)))
        flow.trainingEventReceived(event)
        flow.disciplineSelected(.chess)
        let reopened = try activePractice(in: flow)

        // When
        flow.trainingEventReceived(event)

        // Then
        #expect(reopened !== first)
        #expect(try activePractice(in: flow) === reopened)
        #expect(flow.navigation?.path == [.practice(.chess)])
    }

    @Test
    func `one training flow keeps separate unfinished boards for all disciplines`() async throws {
        // Given
        let storage = try TrainingProgress.inMemory()
        let catalog = try makePuzzleCatalog()
        let flow = makeFlow(
            plan: DefaultTrainingPlan(puzzleCatalog: catalog, progress: storage),
            puzzleCatalog: catalog,
            progress: storage,
        )
        let training = flow.training
        var boards: [Discipline: PracticeBoardModel] = [:]

        // When
        flow.navigation?.path = []
        for discipline in Discipline.allCases {
            flow.disciplineSelected(discipline)
            let practice = try activePractice(in: flow)
            await practice.screenLoadTaskStarted()
            boards[discipline] = try board(in: practice)
            flow.navigation?.path = []
        }

        // Then
        for discipline in Discipline.allCases {
            flow.disciplineSelected(discipline)
            guard case let .practice(current, child) = flow.currentRouteModel else {
                Issue.record("Expected a training route")
                return
            }
            #expect(current == discipline)
            #expect(child === training)
            let practice = try activePractice(in: flow)
            #expect(try board(in: practice) === boards[discipline])
            flow.navigation?.path = []
            #expect(training.practice == nil)
        }
    }

    @Test
    func `dismissed setup cannot start a series on a later visit`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        let training = flow.training
        let practice = try activePractice(in: flow)
        let id = ObjectIdentifier(practice)
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        training.themesTapped(from: id)
        let old = try #require(training.setup)
        training.setupDismissed(from: old.id)
        training.themesTapped(from: id)
        let current = try #require(training.setup)

        // When
        training.seriesStarted(series, from: old.id)
        training.setupDismissed(from: old.id)

        // Then
        #expect(training.setup === current)
        #expect(training.practice === practice)
    }

    @Test(arguments: [PracticeProgressSpy.Failure.submit, .refresh])
    func `retry after a failed write or count refresh credits exactly one solution`(
        failure: PracticeProgressSpy.Failure,
    ) async throws {
        // Given
        let storage = try TrainingProgress.inMemory()
        let progress = PracticeProgressSpy(storage: storage, failure: failure)
        let catalog = try makePuzzleCatalog()
        let flow = makeFlow(
            plan: DefaultTrainingPlan(puzzleCatalog: catalog, progress: storage),
            puzzleCatalog: catalog,
            progress: storage,
            practiceProgress: progress,
            agent: StubStatisticsAgent(),
        )
        let screen = try activePractice(in: flow)
        await screen.screenLoadTaskStarted()
        guard case let .playing(board, model) = screen.state else {
            Issue.record("Expected a playable puzzle")
            return
        }
        await model.screenDidAppear()

        // When
        solve(board, in: screen)
        let saved = await model.completionSaved()

        // Then
        #expect(!saved)
        #expect(model.failure == (failure == .submit ? .solve : .refreshAfterSolve))
        #expect(!model.canChangePuzzle)
        #expect(try self.board(in: screen) === board)
        #expect(progress.submissions == 1)
        #expect(try await storage.completed(in: .chess).count == (failure == .submit ? 0 : 1))

        // When
        model.retryTapped()
        model.retryTapped()
        let ready = await screen.preparePuzzleAction(.next)

        // Then
        #expect(ready)
        #expect(model.status == .idle)
        #expect(model.today == 1)
        #expect(progress.submissions == (failure == .submit ? 2 : 1))
        #expect(try await storage.completed(in: .chess) == [board.puzzle.id])
        #expect(try await storage.attempts(in: .chess).count == 1)
    }

    @Test(.timeLimit(.minutes(1)))
    func `settings keep the session paused across background and foreground until dismissal`() async throws {
        // Given
        let storage = try TrainingProgress.inMemory()
        let progress = PracticeProgressSpy(storage: storage, failure: nil)
        let catalog = try makePuzzleCatalog()
        let flow = makeFlow(
            plan: DefaultTrainingPlan(puzzleCatalog: catalog, progress: storage),
            puzzleCatalog: catalog,
            progress: storage,
            practiceProgress: progress,
            agent: StubStatisticsAgent(),
        )
        let screen = try activePractice(in: flow)
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        var observedPhase: ScenePhase?
        let container = ObservedFlow(flow: flow) { observedPhase = $0 }
        let host = UIHostingController(rootView: container.environment(\.scenePhase, .active))
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        try await waitUntil("Practice started") { screen.acceptsMoves && !progress.events.isEmpty }

        // When
        flow.training.themesTapped(from: ObjectIdentifier(screen))
        try await waitUntil("Settings presented") { progress.events.count >= 2 && host.presentedViewController != nil }
        host.rootView = container.environment(\.scenePhase, .background)
        try await waitUntil("App entered background") { observedPhase == .background }
        host.rootView = container.environment(\.scenePhase, .active)
        try await waitUntil("App became active") { observedPhase == .active }
        await screen.journal.flush()

        // Then
        #expect(flow.training.setup != nil)
        try #require(progress.events.count == 2)
        guard case .paused = progress.events[1].action else {
            Issue.record("Opening settings should pause the visit")
            return
        }

        // When
        let setup = try #require(flow.training.setup)
        flow.training.setupDismissed(from: setup.id)
        try await waitUntil("Settings dismissed") { progress.events.count >= 3 && host.presentedViewController == nil }
        flow.navigation?.path.removeLast()
        try await waitUntil("Session exited") { progress.events.count >= 4 }
        await screen.journal.flush()

        // Then
        let events = progress.events
        try #require(events.count == 4)
        guard case .started = events[0].action, case .resumed = events[2].action, case .exited = events[3].action else {
            Issue.record("Expected one start, pause, resume and exit")
            return
        }
        #expect(events[1].activeSeconds == events[2].activeSeconds)
        #expect(events[1].sessionSeconds == events[2].sessionSeconds)
        #expect(events.allSatisfy { $0.sessionID == events[0].sessionID })
    }
}

private struct ObservedFlow: View {
    @Environment(\.scenePhase)
    private var phase
    let flow: AppFlow
    let onPhaseChanged: (ScenePhase) -> Void

    var body: some View {
        AppFlowContainer(flow: flow)
            .onChange(of: phase, initial: true) { _, value in onPhaseChanged(value) }
    }
}
